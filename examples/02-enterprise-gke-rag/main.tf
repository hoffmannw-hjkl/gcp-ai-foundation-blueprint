terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 6.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5.0"
    }
  }
}

provider "google" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}

provider "google-beta" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}

resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
  numeric = true
}

locals {
  name_prefix            = "${var.resource_prefix}-${random_string.suffix.result}"
  effective_kms_key_name = var.enable_kms ? module.security_kms[0].crypto_key_id : ""
}

module "networking" {
  source = "../../modules/networking"

  project_id                       = var.project_id
  region                           = var.region
  network_name                     = "${local.name_prefix}-vpc"
  subnet_name                      = "${local.name_prefix}-subnet"
  subnet_cidr                      = "10.10.0.0/20"
  pods_cidr_name                   = "gke-pods"
  pods_cidr                        = "10.20.0.0/16"
  services_cidr_name               = "gke-services"
  services_cidr                    = "10.30.0.0/20"
  enable_firewall_logs             = true
  nat_log_filter                   = "ALL"
  create_iap_firewall_rule         = false
  enable_private_service_access    = true
  enable_restricted_googleapis_dns = coalesce(var.enable_restricted_googleapis_dns, var.enable_vpc_sc)
  enable_secure_web_proxy          = var.enable_secure_web_proxy
  swp_proxy_subnet_cidr            = var.swp_proxy_subnet_cidr
  swp_allowed_urls                 = var.swp_allowed_urls
}

module "waf" {
  source = "../../modules/security-waf"

  project_id                 = var.project_id
  policy_name                = "${local.name_prefix}-waf"
  enable_adaptive_protection = true
  enable_owasp_rules         = true
  enforce_sqli_xss           = true
  enable_rate_limiting       = true
  create_external_ip         = true
  domain_name                = var.domain_name
  admin_email                = var.admin_email
}

module "security_kms" {
  count  = var.enable_kms ? 1 : 0
  source = "../../modules/security-kms"

  project_id                    = var.project_id
  region                        = var.region
  keyring_name                  = "${local.name_prefix}-keyring"
  key_name                      = "${local.name_prefix}-cmek"
  protection_level              = var.kms_protection_level
  enable_artifact_registry_cmek = true
  enable_secret_manager_cmek    = var.enable_ai_governance
  enable_gke_cmek               = true
  enable_bastion_cmek           = true
  manage_sibling_service_apis   = false
}

module "data_ai" {
  source = "../../modules/data-ai-foundation"

  project_id                             = var.project_id
  region                                 = var.region
  dataset_id                             = "${replace(local.name_prefix, "-", "_")}_lakehouse"
  dataset_friendly_name                  = "Enterprise RAG Lakehouse (${local.name_prefix})"
  random_suffix                          = random_string.suffix.result
  enable_ingestion_sa                    = true
  enable_ingestion_dataset_iam           = true
  enable_gke_ingestion_workload_identity = false
  enable_vector_rls                      = var.enable_vector_rls
  enable_vector_rls_reader_policy        = false
  enable_cmek                            = var.enable_kms
  kms_key_name                           = local.effective_kms_key_name
}

module "gke" {
  source = "../../modules/compute-gke"

  project_id                    = var.project_id
  region                        = var.region
  cluster_name                  = "${local.name_prefix}-cluster"
  network_id                    = module.networking.network_id
  subnet_id                     = module.networking.subnet_id
  pods_secondary_range_name     = module.networking.pods_secondary_range_name
  services_secondary_range_name = module.networking.services_secondary_range_name
  enable_private_endpoint       = true
  master_authorized_cidr_blocks = [
    {
      cidr_block   = module.networking.subnet_cidr
      display_name = "Enterprise AI Private Subnet"
    }
  ]
  enable_cmek                 = var.enable_kms
  kms_key_name                = local.effective_kms_key_name
  kubernetes_namespace        = var.gke_kubernetes_namespace
  kubernetes_service_account  = var.gke_kubernetes_service_account
  dataset_id                  = module.data_ai.dataset_id
  rag_bucket_name             = module.data_ai.rag_bucket_name
  artifacts_bucket_name       = module.data_ai.artifacts_bucket_name
  enable_dataset_iam          = true
  enable_rag_bucket_iam       = true
  enable_artifacts_bucket_iam = true
  rag_read_only_mode          = var.rag_read_only_mode
  deletion_protection         = var.deletion_protection
}

resource "google_service_account_iam_member" "gke_ingestion_workload_identity" {
  service_account_id = module.data_ai.ingestion_service_account_name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.gke_kubernetes_namespace}/${var.gke_ingestion_service_account}]"
  depends_on         = [module.gke]
}

resource "google_bigquery_row_access_policy" "rag_embeddings_runtime_reader" {
  count            = var.enable_vector_rls ? 1 : 0
  project          = var.project_id
  dataset_id       = module.data_ai.dataset_id
  table_id         = module.data_ai.vector_table_id
  policy_id        = "rag_principal_acl_filter"
  filter_predicate = "SESSION_USER() IN UNNEST(allowed_principals) OR '*' IN UNNEST(allowed_principals)"
  grantees = distinct(concat(
    ["serviceAccount:${module.gke.workload_service_account_email}"],
    var.vector_rls_reader_grantees
  ))
}

module "bastion" {
  source = "../../modules/bastion"

  project_id               = var.project_id
  zone                     = var.zone
  bastion_name             = "${local.name_prefix}-bastion"
  network_id               = module.networking.network_id
  subnet_id                = module.networking.subnet_id
  create_iap_firewall_rule = true
  enable_firewall_logs     = true
  enable_cmek              = var.enable_kms
  kms_key_name             = local.effective_kms_key_name
}

module "observability" {
  source = "../../modules/observability"

  project_id                 = var.project_id
  region                     = var.region
  sink_name                  = "${local.name_prefix}-sink"
  create_log_dataset         = true
  log_dataset_name           = "${replace(local.name_prefix, "-", "_")}_logs"
  enable_cmek                = var.enable_kms
  kms_key_name               = local.effective_kms_key_name
  enable_genai_observability = true
  enable_dashboard           = true
}

module "artifact_registry" {
  source = "../../modules/artifact-registry"

  project_id     = var.project_id
  region         = var.region
  repository_id  = "${local.name_prefix}-docker"
  kms_key_name   = local.effective_kms_key_name
  immutable_tags = var.deletion_protection
  reader_members = {
    gke = "serviceAccount:${module.gke.workload_service_account_email}"
  }
}

module "ai_governance" {
  count  = var.enable_ai_governance ? 1 : 0
  source = "../../modules/ai-governance"

  project_id                            = var.project_id
  region                                = var.region
  model_armor_template_id               = "${local.name_prefix}-guardrail"
  enable_model_armor_floor_setting      = var.enable_model_armor_floor_setting
  model_armor_floor_integrated_services = var.model_armor_floor_integrated_services
  secret_id                             = "${local.name_prefix}-app-config"
  enable_cmek                           = var.enable_kms
  kms_key_name                          = local.effective_kms_key_name
  deletion_protection                   = var.deletion_protection
  secret_accessor_members = {
    gke = "serviceAccount:${module.gke.workload_service_account_email}"
  }
  model_armor_user_members = {
    gke = "serviceAccount:${module.gke.workload_service_account_email}"
  }
  enable_vpc_sc         = var.enable_vpc_sc
  access_policy_id      = var.access_policy_id
  vpc_sc_perimeter_name = "${replace(local.name_prefix, "-", "_")}_perimeter"
}
