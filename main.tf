# ==============================================================================
# GCP AI Foundation Blueprint - Root Module
# Standards: Argolis, Google Cloud Well-Architected, Elevate & Spark
# ==============================================================================

# ------------------------------------------------------------------------------
# Collision-Resistant Random Suffix (Cloud Foundation Fabric / FAST pattern)
# ------------------------------------------------------------------------------
resource "random_string" "suffix" {
  count   = var.enable_random_suffix ? 1 : 0
  length  = var.random_suffix_length
  special = false
  upper   = false
  numeric = true
}

locals {
  name_prefix                      = var.enable_random_suffix ? "${var.resource_prefix}-${random_string.suffix[0].result}" : var.resource_prefix
  enable_cmek                      = var.kms_key_name != "" || var.enable_kms
  effective_kms_key_name           = var.kms_key_name != "" ? var.kms_key_name : (var.enable_kms ? module.security_kms[0].crypto_key_id : "")
  enable_private_service_access    = var.enable_private_service_access != null ? var.enable_private_service_access : var.enable_gke
  enable_restricted_googleapis_dns = coalesce(var.enable_restricted_googleapis_dns, var.enable_vpc_sc)
  effective_rag_read_only_mode     = coalesce(var.rag_read_only_mode, var.enable_gke)
  has_compute_sa                   = var.enable_gke || var.enable_cloudrun
  compute_sa_members = merge(
    var.enable_gke ? { gke = "serviceAccount:${module.gke[0].workload_service_account_email}" } : {},
    var.enable_cloudrun ? { cloudrun = "serviceAccount:${module.cloudrun[0].service_account_email}" } : {}
  )
  has_lakehouse_editors = var.enable_ingestion_sa || (!local.effective_rag_read_only_mode && local.has_compute_sa)
  has_lakehouse_viewers = local.effective_rag_read_only_mode && local.has_compute_sa
  lakehouse_editor_members = distinct(concat(
    var.enable_ingestion_sa ? ["serviceAccount:${module.data_ai.ingestion_service_account_email}"] : [],
    !local.effective_rag_read_only_mode ? values(local.compute_sa_members) : []
  ))
  lakehouse_viewer_members       = local.effective_rag_read_only_mode ? values(local.compute_sa_members) : []
  has_vector_rls_runtime_readers = local.has_compute_sa || length(var.vector_rls_reader_grantees) > 0
  vector_rls_runtime_grantees = distinct(concat(
    values(local.compute_sa_members),
    var.vector_rls_reader_grantees
  ))
}

# 1. Foundation Networking (VPC, Subnet, Secondary Ranges, Cloud NAT, PSA, Optional SWP)
module "networking" {
  source = "./modules/networking"

  project_id                       = var.project_id
  region                           = var.region
  network_name                     = "${local.name_prefix}-vpc"
  subnet_name                      = "${local.name_prefix}-subnet"
  subnet_cidr                      = "10.10.0.0/20"
  pods_cidr_name                   = "gke-pods"
  pods_cidr                        = "10.20.0.0/16"
  services_cidr_name               = "gke-services"
  services_cidr                    = "10.30.0.0/20"
  enable_flow_logs                 = true
  enable_firewall_logs             = true
  nat_log_filter                   = var.nat_log_filter
  create_iap_firewall_rule         = false
  enable_private_service_access    = local.enable_private_service_access
  enable_restricted_googleapis_dns = local.enable_restricted_googleapis_dns
  enable_secure_web_proxy          = var.enable_secure_web_proxy
  swp_proxy_subnet_cidr            = var.swp_proxy_subnet_cidr
  swp_allowed_urls                 = var.swp_allowed_urls
  labels                           = var.labels
}

# 2. Security & Cloud Armor WAF
module "security_waf" {
  count  = var.enable_waf ? 1 : 0
  source = "./modules/security-waf"

  project_id                 = var.project_id
  policy_name                = "${local.name_prefix}-waf-policy"
  enable_adaptive_protection = true
  enable_owasp_rules         = true
  enforce_sqli_xss           = var.waf_enforce_sqli_xss
  enable_rate_limiting       = true
  allowed_ip_ranges          = var.allowed_ip_ranges
  excluded_upload_paths      = var.excluded_upload_paths
  create_external_ip         = true
  ip_name                    = "${local.name_prefix}-global-ip"
  domain_name                = var.domain_name
  ssl_cert_name              = "${local.name_prefix}-ssl-cert"
  admin_email                = var.admin_email
  cloudrun_iap_members       = var.cloudrun_iap_members
  enable_cloudrun_lb         = var.enable_cloudrun && var.enable_waf
  cloudrun_service_name      = var.enable_cloudrun ? module.cloudrun[0].service_name : ""
  cloudrun_region            = var.region
}

# 3. Data & AI Foundation (Vertex AI APIs, BigQuery Lakehouse, GCS RAG Buckets, Ingestion SA & RLS)
module "data_ai" {
  source = "./modules/data-ai-foundation"

  project_id                             = var.project_id
  region                                 = var.region
  dataset_id                             = "${replace(local.name_prefix, "-", "_")}_lakehouse"
  dataset_friendly_name                  = "AI Lakehouse (${local.name_prefix})"
  delete_contents_on_destroy             = var.force_destroy
  rag_bucket_name                        = "${var.project_id}-${local.name_prefix}-rag-docs"
  artifacts_bucket_name                  = "${var.project_id}-${local.name_prefix}-artifacts"
  force_destroy                          = var.force_destroy
  enable_vector_table                    = var.enable_vector_table
  enable_ingestion_sa                    = var.enable_ingestion_sa
  enable_ingestion_dataset_iam           = !var.restrict_bigquery_default_access
  enable_gke_ingestion_workload_identity = false
  gke_kubernetes_namespace               = var.gke_kubernetes_namespace
  gke_ingestion_service_account          = var.gke_ingestion_service_account
  enable_vector_rls                      = var.enable_vector_rls
  enable_vector_rls_reader_policy        = false
  vector_rls_admin_grantees              = var.vector_rls_admin_grantees
  enable_cmek                            = local.enable_cmek
  kms_key_name                           = local.effective_kms_key_name
  labels                                 = var.labels
}

# 4. Compute: Private GKE Autopilot (Optional)
module "gke" {
  count  = var.enable_gke ? 1 : 0
  source = "./modules/compute-gke"

  project_id                    = var.project_id
  region                        = var.region
  cluster_name                  = "${local.name_prefix}-gke"
  network_id                    = module.networking.network_id
  subnet_id                     = module.networking.subnet_id
  pods_secondary_range_name     = module.networking.pods_secondary_range_name
  services_secondary_range_name = module.networking.services_secondary_range_name
  master_ipv4_cidr_block        = "172.16.254.0/28"
  enable_private_endpoint       = var.enable_bastion
  master_authorized_cidr_blocks = [
    {
      cidr_block   = module.networking.subnet_cidr
      display_name = "AI Foundation Private Subnet"
    }
  ]
  enable_cmek                 = local.enable_cmek
  kms_key_name                = local.effective_kms_key_name
  kubernetes_namespace        = var.gke_kubernetes_namespace
  kubernetes_service_account  = var.gke_kubernetes_service_account
  deletion_protection         = var.deletion_protection
  enable_gke_backup           = var.enable_backup_dr
  dataset_id                  = module.data_ai.dataset_id
  rag_bucket_name             = module.data_ai.rag_bucket_name
  artifacts_bucket_name       = module.data_ai.artifacts_bucket_name
  enable_dataset_iam          = !var.restrict_bigquery_default_access
  enable_rag_bucket_iam       = true
  enable_artifacts_bucket_iam = true
  rag_read_only_mode          = local.effective_rag_read_only_mode
}

# 5. Compute: Serverless Cloud Run (Optional)
module "cloudrun" {
  count  = var.enable_cloudrun ? 1 : 0
  source = "./modules/compute-cloudrun"

  project_id                  = var.project_id
  region                      = var.region
  service_name                = "${local.name_prefix}-service"
  vpc_network_name            = module.networking.network_name
  subnet_name                 = module.networking.subnet_name
  enable_direct_vpc_egress    = true
  ingress_settings            = var.enable_waf ? "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER" : "INGRESS_TRAFFIC_ALL"
  enable_cmek                 = local.enable_cmek
  kms_key_name                = local.effective_kms_key_name
  deletion_protection         = var.deletion_protection
  dataset_id                  = module.data_ai.dataset_id
  rag_bucket_name             = module.data_ai.rag_bucket_name
  artifacts_bucket_name       = module.data_ai.artifacts_bucket_name
  enable_dataset_iam          = !var.restrict_bigquery_default_access
  enable_rag_bucket_iam       = true
  enable_artifacts_bucket_iam = true
  rag_read_only_mode          = local.effective_rag_read_only_mode
  container_image             = "us-docker.pkg.dev/cloudrun/container/hello"
  min_instance_count          = 0
  max_instance_count          = 5
}

# Dedicated GKE Workload Identity binding for the RAG ingestion SA (ordered after GKE pool creation)
resource "google_service_account_iam_member" "gke_ingestion_workload_identity" {
  count              = var.enable_gke && var.enable_ingestion_sa ? 1 : 0
  service_account_id = module.data_ai.ingestion_service_account_name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.gke_kubernetes_namespace}/${var.gke_ingestion_service_account}]"
  depends_on         = [module.gke]
}

# Authoritative BigQuery Lakehouse IAM policy (strips default projectReaders/projectWriters)
data "google_iam_policy" "lakehouse_dataset" {
  count = var.restrict_bigquery_default_access ? 1 : 0

  binding {
    role    = "roles/bigquery.dataOwner"
    members = distinct(concat(["projectOwners"], var.bigquery_owner_members))
  }

  dynamic "binding" {
    for_each = local.has_lakehouse_editors ? [1] : []
    content {
      role    = "roles/bigquery.dataEditor"
      members = local.lakehouse_editor_members
    }
  }

  dynamic "binding" {
    for_each = local.has_lakehouse_viewers ? [1] : []
    content {
      role    = "roles/bigquery.dataViewer"
      members = local.lakehouse_viewer_members
    }
  }
}

resource "google_bigquery_dataset_iam_policy" "lakehouse_dataset" {
  count       = var.restrict_bigquery_default_access ? 1 : 0
  project     = var.project_id
  dataset_id  = module.data_ai.dataset_id
  policy_data = data.google_iam_policy.lakehouse_dataset[0].policy_data
}

# BigQuery Vector Store Row-Level Security (RLS) policy for runtime compute SAs & custom readers (acyclic DAG)
resource "google_bigquery_row_access_policy" "rag_embeddings_runtime_reader" {
  count            = var.enable_vector_table && var.enable_vector_rls && local.has_vector_rls_runtime_readers ? 1 : 0
  project          = var.project_id
  dataset_id       = module.data_ai.dataset_id
  table_id         = module.data_ai.vector_table_id
  policy_id        = "rag_principal_acl_filter"
  filter_predicate = "SESSION_USER() IN UNNEST(allowed_principals) OR '*' IN UNNEST(allowed_principals)"
  grantees         = local.vector_rls_runtime_grantees
}

# 6. Bastion Host (Argolis Compliant: Zero Public IP, SA-Targeted IAP SSH Access)
module "bastion" {
  count  = var.enable_bastion ? 1 : 0
  source = "./modules/bastion"

  project_id               = var.project_id
  zone                     = var.zone
  bastion_name             = "${local.name_prefix}-bastion"
  network_id               = module.networking.network_id
  subnet_id                = module.networking.subnet_id
  create_iap_firewall_rule = true
  enable_firewall_logs     = true
  enable_cmek              = local.enable_cmek
  kms_key_name             = local.effective_kms_key_name
  machine_type             = "e2-small"
  enable_tinyproxy         = true
}

# 7. Unified Observability (Cloud Logging to BigQuery & Monitoring Dashboard)
module "observability" {
  count  = var.enable_observability ? 1 : 0
  source = "./modules/observability"

  project_id                 = var.project_id
  region                     = var.region
  sink_name                  = "${local.name_prefix}-log-sink"
  create_log_dataset         = true
  log_dataset_name           = "${replace(local.name_prefix, "-", "_")}_logs"
  restrict_default_access    = var.restrict_bigquery_default_access
  dataset_owner_members      = var.bigquery_owner_members
  enable_cmek                = local.enable_cmek
  kms_key_name               = local.effective_kms_key_name
  force_destroy              = var.force_destroy
  alert_email_address        = var.alert_email
  high_latency_threshold_ms  = var.high_latency_threshold_ms
  enable_cloudrun_alerts     = var.enable_cloudrun
  enable_genai_observability = var.enable_genai_observability
  exclude_vpc_flow_logs      = var.exclude_vpc_flow_logs != null ? var.exclude_vpc_flow_logs : !var.enable_gke
  enable_dashboard           = true
  dashboard_display_name     = "🤖 AI Foundation (${local.name_prefix}) - Cockpit Observabilité"
}


# 8. FinOps: Cloud Billing Budget Alert (Optional)
module "finops_budget" {
  count  = var.billing_account != "" ? 1 : 0
  source = "./modules/finops-budget"

  billing_account_id = var.billing_account
  project_id         = var.project_id
  display_name       = "${local.name_prefix}-monthly-budget"
  budget_amount      = var.budget_amount
  currency_code      = var.budget_currency
  alert_emails       = var.alert_email != "" ? [var.alert_email] : []
}

# 9. Backup & Disaster Recovery (Optional: WORM Vaults & GKE Workload State)
module "backup_dr" {
  count  = var.enable_backup_dr ? 1 : 0
  source = "./modules/backup-dr"

  project_id                  = var.project_id
  region                      = var.region
  dr_region                   = var.dr_region
  vault_prefix                = local.name_prefix
  daily_retention_days        = var.backup_daily_retention_days
  weekly_retention_weeks      = var.backup_weekly_retention_weeks
  enable_geo_vault            = var.enable_geo_dr_vault
  vault_effective_time        = var.backup_vault_effective_time
  vault_access_restriction    = var.backup_vault_access_restriction
  enable_gke_workload_backup  = var.enable_gke
  gke_cluster_id              = var.enable_gke ? module.gke[0].cluster_id : ""
  gke_backup_delete_lock_days = var.gke_backup_delete_lock_days
  gke_backup_retention_locked = var.gke_backup_retention_locked != null ? var.gke_backup_retention_locked : (var.deletion_protection && var.gke_backup_delete_lock_days > 0)
  enable_bastion_backup       = var.enable_bastion
  bastion_instance_id         = var.enable_bastion ? module.bastion[0].instance_self_link : ""
  bastion_zone                = var.zone
  enable_cmek                 = local.enable_cmek
  kms_key_name                = local.effective_kms_key_name
}

# 10. Artifact Registry (Optional: Regional Docker Registry with Cleanup Policies)
module "artifact_registry" {
  count  = var.enable_artifact_registry ? 1 : 0
  source = "./modules/artifact-registry"

  project_id     = var.project_id
  region         = var.region
  repository_id  = "${local.name_prefix}-docker"
  kms_key_name   = local.effective_kms_key_name
  immutable_tags = var.deletion_protection
  reader_members = local.compute_sa_members
  labels         = var.labels
}

# 11. Security: Managed Cloud KMS CMEK (Optional: 90-Day Automatic Rotation)
module "security_kms" {
  count  = var.enable_kms && var.kms_key_name == "" ? 1 : 0
  source = "./modules/security-kms"

  project_id                    = var.project_id
  region                        = var.region
  keyring_name                  = "${local.name_prefix}-keyring"
  key_name                      = "${local.name_prefix}-cmek"
  rotation_period               = var.kms_rotation_period
  protection_level              = var.kms_protection_level
  enable_artifact_registry_cmek = var.enable_artifact_registry
  enable_secret_manager_cmek    = var.enable_ai_governance
  enable_gke_backup_cmek        = var.enable_backup_dr && var.enable_gke
  enable_gke_cmek               = var.enable_gke
  enable_cloudrun_cmek          = var.enable_cloudrun
  enable_bastion_cmek           = var.enable_bastion
  manage_sibling_service_apis   = false
  labels                        = var.labels
}

# 12. Sovereign AI Governance (Optional: Model Armor, Secret Manager, Discovery Engine, VPC-SC)
module "ai_governance" {
  count  = var.enable_ai_governance ? 1 : 0
  source = "./modules/ai-governance"

  project_id                            = var.project_id
  region                                = var.region
  model_armor_template_id               = "${local.name_prefix}-guardrail"
  enable_model_armor_floor_setting      = var.enable_model_armor_floor_setting
  model_armor_floor_integrated_services = var.model_armor_floor_integrated_services
  secret_id                             = "${local.name_prefix}-app-config"
  enable_cmek                           = local.enable_cmek
  kms_key_name                          = local.effective_kms_key_name
  deletion_protection                   = var.deletion_protection
  force_destroy                         = var.force_destroy
  secret_accessor_members               = local.compute_sa_members
  model_armor_user_members              = local.compute_sa_members
  enable_agent_engine_staging           = var.enable_agent_engine_staging
  agent_engine_staging_bucket_name      = "${var.project_id}-${local.name_prefix}-agent-staging"
  enable_pt_smoothing_queue             = var.enable_pt_smoothing_queue
  pt_queue_name                         = "${local.name_prefix}-pt-smoothing"
  enable_vpc_sc                         = var.enable_vpc_sc
  access_policy_id                      = var.access_policy_id
  vpc_sc_perimeter_name                 = "${replace(local.name_prefix, "-", "_")}_perimeter"
  labels                                = var.labels
}

