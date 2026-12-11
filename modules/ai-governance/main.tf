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

resource "google_project_service" "cloudtasks" {
  count                      = var.enable_pt_smoothing_queue ? 1 : 0
  project                    = var.project_id
  service                    = "cloudtasks.googleapis.com"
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

# ------------------------------------------------------------------------------
# Infra-Enforced Model Armor Project Floor Setting (Inline Vertex AI & MCP)
# ------------------------------------------------------------------------------
resource "google_model_armor_floorsetting" "project_floor" {
  count                            = var.enable_model_armor_floor_setting ? 1 : 0
  parent                           = "projects/${var.project_id}"
  location                         = "global"
  enable_floor_setting_enforcement = true
  integrated_services              = var.model_armor_floor_integrated_services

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

  dynamic "ai_platform_floor_setting" {
    for_each = contains(var.model_armor_floor_integrated_services, "AI_PLATFORM") ? [1] : []
    content {
      inspect_and_block    = var.model_armor_enforcement_type == "INSPECT_AND_BLOCK" ? true : null
      inspect_only         = var.model_armor_enforcement_type == "INSPECT_ONLY" ? true : null
      enable_cloud_logging = true
    }
  }

  dynamic "google_mcp_server_floor_setting" {
    for_each = contains(var.model_armor_floor_integrated_services, "GOOGLE_MCP_SERVER") ? [1] : []
    content {
      inspect_and_block    = var.model_armor_enforcement_type == "INSPECT_AND_BLOCK" ? true : null
      inspect_only         = var.model_armor_enforcement_type == "INSPECT_ONLY" ? true : null
      enable_cloud_logging = true
    }
  }

  floor_setting_metadata {
    multi_language_detection {
      enable_multi_language_detection = true
    }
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
  use_cmek                      = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
  effective_staging_bucket_name = var.agent_engine_staging_bucket_name != "" ? var.agent_engine_staging_bucket_name : "${var.project_id}-agent-engine-staging"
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

# ------------------------------------------------------------------------------
# Vertex AI Agent Engine / ADK Staging Bucket (Regional, UBLA, PAP, Optional CMEK)
# ------------------------------------------------------------------------------
resource "google_storage_bucket" "agent_engine_staging" {
  count                       = var.enable_agent_engine_staging ? 1 : 0
  name                        = local.effective_staging_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy

  versioning {
    enabled = true
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      days_since_noncurrent_time = 30
      with_state                 = "ARCHIVED"
    }
  }

  dynamic "encryption" {
    for_each = local.use_cmek ? [1] : []
    content {
      default_kms_key_name = var.kms_key_name
    }
  }

  labels = var.labels
}

resource "google_storage_bucket_iam_member" "agent_engine_staging_users" {
  for_each = var.enable_agent_engine_staging ? var.model_armor_user_members : {}
  bucket   = google_storage_bucket.agent_engine_staging[0].name
  role     = "roles/storage.objectUser"
  member   = each.value
}

# ------------------------------------------------------------------------------
# Cloud Tasks Queue for Vertex AI Provisioned Throughput (PT) Burst Smoothing
# ------------------------------------------------------------------------------
resource "google_cloud_tasks_queue" "vertex_pt_smoothing" {
  count    = var.enable_pt_smoothing_queue ? 1 : 0
  project  = var.project_id
  location = var.region
  name     = var.pt_queue_name

  rate_limits {
    max_dispatches_per_second = var.pt_max_dispatches_per_second
    max_concurrent_dispatches = var.pt_max_concurrent_dispatches
  }

  retry_config {
    max_attempts = 5
    min_backoff  = "1s"
    max_backoff  = "30s"
  }

  stackdriver_logging_config {
    sampling_ratio = 1.0
  }

  depends_on = [google_project_service.cloudtasks]
}

resource "google_project_iam_member" "cloudtasks_enqueuers" {
  for_each   = var.enable_pt_smoothing_queue ? var.model_armor_user_members : {}
  project    = var.project_id
  role       = "roles/cloudtasks.enqueuer"
  member     = each.value
  depends_on = [google_project_service.cloudtasks]
}
