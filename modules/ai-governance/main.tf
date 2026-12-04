terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

# ------------------------------------------------------------------------------
# API Enablement (Model Armor, Secret Manager & Discovery Engine)
# ------------------------------------------------------------------------------
resource "google_project_service" "modelarmor" {
  project                    = var.project_id
  service                    = "modelarmor.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "secretmanager" {
  project                    = var.project_id
  service                    = "secretmanager.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "discoveryengine" {
  project                    = var.project_id
  service                    = "discoveryengine.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "accesscontextmanager" {
  count                      = var.enable_vpc_sc && var.access_policy_id != "" ? 1 : 0
  project                    = var.project_id
  service                    = "accesscontextmanager.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ------------------------------------------------------------------------------
# Model Armor Guardrail Template (Prompt Injection, Jailbreak, SDP, RAI, URI)
# ------------------------------------------------------------------------------
resource "google_model_armor_template" "guardrail" {
  project     = var.project_id
  location    = var.region
  template_id = var.model_armor_template_id
  labels      = var.labels

  filter_config {
    pi_and_jailbreak_filter_settings {
      filter_enforcement = "ENABLED"
      confidence_level   = var.model_armor_pi_confidence_level
    }

    malicious_uri_filter_settings {
      filter_enforcement = "ENABLED"
    }

    sdp_settings {
      basic_config {
        filter_enforcement = "ENABLED"
      }
    }

    rai_settings {
      rai_filters {
        filter_type      = "DANGEROUS"
        confidence_level = var.model_armor_rai_confidence_level
      }
      rai_filters {
        filter_type      = "HATE_SPEECH"
        confidence_level = var.model_armor_rai_confidence_level
      }
      rai_filters {
        filter_type      = "HARASSMENT"
        confidence_level = var.model_armor_rai_confidence_level
      }
      rai_filters {
        filter_type      = "SEXUALLY_EXPLICIT"
        confidence_level = var.model_armor_rai_confidence_level
      }
    }
  }

  template_metadata {
    enforcement_type        = var.model_armor_enforcement_type
    log_template_operations = true
    log_sanitize_operations = true
  }

  depends_on = [google_project_service.modelarmor]
}

resource "google_project_iam_member" "model_armor_users" {
  for_each   = var.model_armor_user_members
  project    = var.project_id
  role       = "roles/modelarmor.user"
  member     = each.value
  depends_on = [google_project_service.modelarmor]
}

locals {
  use_cmek = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
}

# ------------------------------------------------------------------------------
# Secret Manager Baseline Secret (Regional Replication + Optional CMEK)
# ------------------------------------------------------------------------------
resource "google_secret_manager_secret" "ai_app_config" {
  project             = var.project_id
  secret_id           = var.secret_id
  deletion_protection = var.deletion_protection
  labels              = var.labels

  replication {
    user_managed {
      replicas {
        location = var.region

        dynamic "customer_managed_encryption" {
          for_each = local.use_cmek ? [1] : []
          content {
            kms_key_name = var.kms_key_name
          }
        }
      }
    }
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret_iam_member" "secret_accessors" {
  for_each  = var.secret_accessor_members
  project   = var.project_id
  secret_id = google_secret_manager_secret.ai_app_config.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

# ------------------------------------------------------------------------------
# Optional VPC Service Controls Perimeter (Gated by access_policy_id != "")
# ------------------------------------------------------------------------------
data "google_project" "current" {
  count      = var.enable_vpc_sc && var.access_policy_id != "" ? 1 : 0
  project_id = var.project_id
}

resource "google_access_context_manager_service_perimeter" "ai_perimeter" {
  count                     = var.enable_vpc_sc && var.access_policy_id != "" ? 1 : 0
  parent                    = "accessPolicies/${var.access_policy_id}"
  name                      = "accessPolicies/${var.access_policy_id}/servicePerimeters/${replace(var.vpc_sc_perimeter_name, "-", "_")}"
  title                     = var.vpc_sc_perimeter_title
  description               = "VPC Service Controls perimeter protecting Vertex AI, BigQuery, GCS, Secret Manager, Artifact Registry, Cloud KMS, Discovery Engine, Model Armor, and Cloud Logging."
  perimeter_type            = "PERIMETER_TYPE_REGULAR"
  use_explicit_dry_run_spec = var.vpc_sc_dry_run

  dynamic "spec" {
    for_each = var.vpc_sc_dry_run ? [1] : []
    content {
      resources           = ["projects/${data.google_project.current[0].number}"]
      access_levels       = var.vpc_sc_access_levels
      restricted_services = var.vpc_sc_restricted_services
      vpc_accessible_services {
        enable_restriction = true
        allowed_services   = var.vpc_sc_vpc_accessible_services
      }
    }
  }

  dynamic "status" {
    for_each = var.vpc_sc_dry_run ? [] : [1]
    content {
      resources           = ["projects/${data.google_project.current[0].number}"]
      access_levels       = var.vpc_sc_access_levels
      restricted_services = var.vpc_sc_restricted_services
      vpc_accessible_services {
        enable_restriction = true
        allowed_services   = var.vpc_sc_vpc_accessible_services
      }
    }
  }

  depends_on = [google_project_service.accesscontextmanager]
}
