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
  }
}

locals {
  use_cmek = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
}

# ------------------------------------------------------------------------------
# API Enablement (Backup & DR Service + Backup for GKE)
# ------------------------------------------------------------------------------
resource "google_project_service" "backupdr" {
  project                    = var.project_id
  service                    = "backupdr.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "gkebackup" {
  count                      = var.enable_gke_workload_backup ? 1 : 0
  project                    = var.project_id
  service                    = "gkebackup.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ------------------------------------------------------------------------------
# 1. Primary Operational Backup Vault (Local Region)
# WORM Compliance: Enforced Minimum Retention Lock & Access Restriction
# ------------------------------------------------------------------------------
resource "google_backup_dr_backup_vault" "vault_daily" {
  provider                                   = google-beta
  project                                    = var.project_id
  location                                   = var.region
  backup_vault_id                            = "${var.vault_prefix}-vault-daily"
  description                                = "Daily Operational Backup Vault with immutable retention lock."
  backup_minimum_enforced_retention_duration = "${var.daily_retention_days * 86400}s"
  effective_time                             = var.vault_effective_time
  access_restriction                         = var.vault_access_restriction
  force_update                               = var.vault_force_update
  allow_missing                              = true

  depends_on = [google_project_service.backupdr]
}

# ------------------------------------------------------------------------------
# 2. Geo-Redundant Disaster Recovery Vault (Secondary Region)
# Anti-Ransomware & Regional Outage Resilience
# ------------------------------------------------------------------------------
resource "google_backup_dr_backup_vault" "vault_geo_dr" {
  count                                      = var.enable_geo_vault ? 1 : 0
  provider                                   = google-beta
  project                                    = var.project_id
  location                                   = var.dr_region
  backup_vault_id                            = "${var.vault_prefix}-vault-geo-dr"
  description                                = "Geo-Redundant DR Backup Vault located in ${var.dr_region}."
  backup_minimum_enforced_retention_duration = "${var.weekly_retention_weeks * 7 * 86400}s"
  effective_time                             = var.vault_effective_time
  access_restriction                         = var.vault_access_restriction
  force_update                               = var.vault_force_update
  allow_missing                              = true

  depends_on = [google_project_service.backupdr]
}

# ------------------------------------------------------------------------------
# 3. GKE Workload & Application State Backup Plan (Backup for GKE)
# Protège l'état applicatif : Deployments, ConfigMaps, Secrets (CMEK) et PVCs
# ------------------------------------------------------------------------------
resource "google_gke_backup_backup_plan" "app_backup_plan" {
  count    = var.enable_gke_workload_backup ? 1 : 0
  project  = var.project_id
  name     = "${var.vault_prefix}-gke-app-backup"
  cluster  = var.gke_cluster_id
  location = var.region

  retention_policy {
    backup_retain_days      = var.gke_backup_retention_days
    backup_delete_lock_days = var.gke_backup_delete_lock_days
    locked                  = var.gke_backup_retention_locked
  }

  backup_schedule {
    cron_schedule = var.gke_backup_cron
  }

  backup_config {
    include_volume_data = true
    include_secrets     = true
    all_namespaces      = true

    dynamic "encryption_key" {
      for_each = local.use_cmek ? [1] : []
      content {
        gcp_kms_encryption_key = var.kms_key_name
      }
    }
  }

  depends_on = [google_project_service.gkebackup]
}
