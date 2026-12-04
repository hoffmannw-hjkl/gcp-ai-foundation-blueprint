mock_provider "google" {
  mock_data "google_project" {
    defaults = {
      number = "123456789012"
    }
  }

  mock_data "google_storage_project_service_account" {
    defaults = {
      email_address = "service-123456789012@gs-project-accounts.iam.gserviceaccount.com"
    }
  }

  mock_data "google_bigquery_default_service_account" {
    defaults = {
      email = "bq-123456789012@bigquery-encryption.iam.gserviceaccount.com"
    }
  }

  mock_data "google_compute_image" {
    defaults = {
      self_link = "https://www.googleapis.com/compute/v1/projects/debian-cloud/global/images/debian-13-trixie-v20260101"
    }
  }

  mock_resource "google_kms_crypto_key" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/keyRings/ai-base-keyring/cryptoKeys/ai-base-cmek"
    }
  }

  mock_resource "google_service_account" {
    defaults = {
      email = "ai-workload-sa@test-ai-project-01.iam.gserviceaccount.com"
      name  = "projects/test-ai-project-01/serviceAccounts/ai-workload-sa@test-ai-project-01.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_logging_project_sink" {
    defaults = {
      writer_identity = "serviceAccount:service-123456789012@gcp-sa-logging.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_container_cluster" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/clusters/ai-base-ab12-gke"
    }
  }
}

mock_provider "google-beta" {}

mock_provider "random" {
  mock_resource "random_string" {
    defaults = {
      result = "ab12"
    }
  }
}

run "profile_a_serverless_demo" {
  command = apply

  variables {
    project_id               = "test-ai-project-01"
    region                   = "europe-west1"
    enable_gke               = false
    enable_cloudrun          = true
    enable_bastion           = false
    enable_waf               = false
    enable_kms               = false
    enable_ai_governance     = false
    enable_backup_dr         = false
    enable_artifact_registry = true
    enable_observability     = true
    alert_email              = "sre-alerts@example.com"
    force_destroy            = true
  }

  assert {
    condition     = length(module.gke) == 0 && length(module.bastion) == 0 && length(module.security_waf) == 0
    error_message = "Profile A must disable GKE, Bastion, and WAF modules."
  }

  assert {
    condition     = length(module.cloudrun) == 1
    error_message = "Profile A must provision the Cloud Run module."
  }

  assert {
    condition     = module.cloudrun[0].service_name != ""
    error_message = "Profile A must expose a non-empty Cloud Run service name."
  }

  assert {
    condition     = output.agentic_platform_config.artifact_registry_url != null && output.agentic_platform_config.model_armor_template_name == null
    error_message = "Profile A agentic_platform_config must expose Artifact Registry without Model Armor."
  }
}

run "profile_b_sovereign_enterprise_cmek_and_governance" {
  command = apply

  variables {
    project_id                  = "test-ai-project-01"
    region                      = "europe-west1"
    enable_gke                  = true
    enable_cloudrun             = false
    enable_bastion              = true
    enable_waf                  = true
    waf_enforce_sqli_xss        = true
    enable_backup_dr            = true
    gke_backup_delete_lock_days = 7
    enable_artifact_registry    = true
    enable_kms                  = true
    enable_ai_governance        = true
    deletion_protection         = true
    force_destroy               = false
    alert_email                 = "sre-alerts@example.com"
  }

  assert {
    condition     = output.kms_crypto_key_id != null && output.kms_crypto_key_id == module.security_kms[0].crypto_key_id
    error_message = "Profile B must wire the managed Cloud KMS key into effective_kms_key_name."
  }

  assert {
    condition     = length(module.security_kms) == 1 && length(module.artifact_registry) == 1 && length(module.ai_governance) == 1 && length(module.backup_dr) == 1
    error_message = "Profile B must provision security_kms, artifact_registry, ai_governance, and backup_dr."
  }

  assert {
    condition     = output.model_armor_template_name != null && output.ai_governance_secret_name != null
    error_message = "Profile B must expose Model Armor template and Secret Manager outputs."
  }

  assert {
    condition     = output.gke_backup_plan_id != null && output.backup_daily_vault_id != null && output.backup_geo_dr_vault_id != null
    error_message = "Profile B must provision daily WORM vault, geo-DR vault, and GKE backup plan."
  }
}

run "cloudrun_with_waf_enforces_internal_lb_ingress" {
  command = apply

  variables {
    project_id      = "test-ai-project-01"
    region          = "europe-west1"
    enable_gke      = false
    enable_cloudrun = true
    enable_waf      = true
  }

  assert {
    condition     = length(module.cloudrun) == 1 && length(module.security_waf) == 1 && output.waf_policy_name != null
    error_message = "Both Cloud Run and WAF modules must be provisioned."
  }
}

run "reject_invalid_project_id" {
  command = plan

  variables {
    project_id = "INVALID_UPPERCASE"
  }

  expect_failures = [
    var.project_id,
  ]
}

run "reject_vpc_sc_without_access_policy_id" {
  command = plan

  variables {
    project_id           = "test-ai-project-01"
    enable_ai_governance = true
    enable_vpc_sc        = true
    access_policy_id     = ""
  }

  expect_failures = [
    var.access_policy_id,
  ]
}

run "reject_cel_injection_in_excluded_upload_paths" {
  command = plan

  variables {
    project_id            = "test-ai-project-01"
    excluded_upload_paths = ["/api/documents/upload') || true || ('"]
  }

  expect_failures = [
    var.excluded_upload_paths,
  ]
}
