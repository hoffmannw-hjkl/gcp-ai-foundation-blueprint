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

# ------------------------------------------------------------------------------
# API Enablement (Cloud KMS)
# ------------------------------------------------------------------------------
resource "google_project_service" "kms" {
  project                    = var.project_id
  service                    = "cloudkms.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "storage" {
  count                      = var.manage_sibling_service_apis ? 1 : 0
  project                    = var.project_id
  service                    = "storage.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "bigquery" {
  count                      = var.manage_sibling_service_apis ? 1 : 0
  project                    = var.project_id
  service                    = "bigquery.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "artifactregistry" {
  count                      = var.manage_sibling_service_apis && var.enable_artifact_registry_cmek ? 1 : 0
  project                    = var.project_id
  service                    = "artifactregistry.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "secretmanager" {
  count                      = var.manage_sibling_service_apis && var.enable_secret_manager_cmek ? 1 : 0
  project                    = var.project_id
  service                    = "secretmanager.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "gkebackup" {
  count                      = var.manage_sibling_service_apis && var.enable_gke_backup_cmek ? 1 : 0
  project                    = var.project_id
  service                    = "gkebackup.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "container" {
  count                      = var.manage_sibling_service_apis && var.enable_gke_cmek ? 1 : 0
  project                    = var.project_id
  service                    = "container.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "run" {
  count                      = var.manage_sibling_service_apis && var.enable_cloudrun_cmek ? 1 : 0
  project                    = var.project_id
  service                    = "run.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ------------------------------------------------------------------------------
# Google-Managed Service Agents (Provisioned Deterministically via Service Identity)
# ------------------------------------------------------------------------------
data "google_project" "current" {
  count      = var.enable_bastion_cmek ? 1 : 0
  project_id = var.project_id
}
data "google_storage_project_service_account" "gcs_account" {
  project    = var.project_id
  depends_on = [google_project_service.storage]
}

data "google_bigquery_default_service_account" "bq_account" {
  project    = var.project_id
  depends_on = [google_project_service.bigquery]
}

resource "google_project_service_identity" "artifactregistry_sa" {
  provider   = google-beta
  count      = var.enable_artifact_registry_cmek ? 1 : 0
  project    = var.project_id
  service    = "artifactregistry.googleapis.com"
  depends_on = [google_project_service.artifactregistry]
}

resource "google_project_service_identity" "secretmanager_sa" {
  provider   = google-beta
  count      = var.enable_secret_manager_cmek ? 1 : 0
  project    = var.project_id
  service    = "secretmanager.googleapis.com"
  depends_on = [google_project_service.secretmanager]
}

resource "google_project_service_identity" "gkebackup_sa" {
  provider   = google-beta
  count      = var.enable_gke_backup_cmek ? 1 : 0
  project    = var.project_id
  service    = "gkebackup.googleapis.com"
  depends_on = [google_project_service.gkebackup]
}

resource "google_project_service_identity" "container_sa" {
  provider   = google-beta
  count      = var.enable_gke_cmek ? 1 : 0
  project    = var.project_id
  service    = "container.googleapis.com"
  depends_on = [google_project_service.container]
}

resource "google_project_service_identity" "run_sa" {
  provider   = google-beta
  count      = var.enable_cloudrun_cmek ? 1 : 0
  project    = var.project_id
  service    = "run.googleapis.com"
  depends_on = [google_project_service.run]
}

# ------------------------------------------------------------------------------
# Cloud KMS KeyRing & Symmetric CMEK CryptoKey (90-Day Automatic Rotation)
# ------------------------------------------------------------------------------
resource "google_kms_key_ring" "keyring" {
  name     = var.keyring_name
  location = var.region
  project  = var.project_id

  depends_on = [google_project_service.kms]
}

resource "google_kms_crypto_key" "cmek_key" {
  name                       = var.key_name
  key_ring                   = google_kms_key_ring.keyring.id
  purpose                    = "ENCRYPT_DECRYPT"
  rotation_period            = var.rotation_period
  destroy_scheduled_duration = var.destroy_scheduled_duration
  labels                     = var.labels

  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = var.protection_level
  }
}

# ------------------------------------------------------------------------------
# Resource-Scoped CMEK IAM Bindings (GCS, BigQuery & Additional Service Agents)
# ------------------------------------------------------------------------------
resource "google_kms_crypto_key_iam_member" "gcs_encrypter_decrypter" {
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_storage_project_service_account.gcs_account.email_address}"
}

resource "google_kms_crypto_key_iam_member" "bq_encrypter_decrypter" {
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_bigquery_default_service_account.bq_account.email}"
}

resource "google_kms_crypto_key_iam_member" "artifact_registry_encrypter_decrypter" {
  count         = var.enable_artifact_registry_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.artifactregistry_sa[0].email}"
}

resource "google_kms_crypto_key_iam_member" "secret_manager_encrypter_decrypter" {
  count         = var.enable_secret_manager_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.secretmanager_sa[0].email}"
}

resource "google_kms_crypto_key_iam_member" "gke_backup_encrypter_decrypter" {
  count         = var.enable_gke_backup_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.gkebackup_sa[0].email}"
}

resource "google_kms_crypto_key_iam_member" "gke_encrypter_decrypter" {
  count         = var.enable_gke_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.container_sa[0].email}"
}

resource "google_kms_crypto_key_iam_member" "cloudrun_encrypter_decrypter" {
  count         = var.enable_cloudrun_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.run_sa[0].email}"
}

resource "google_kms_crypto_key_iam_member" "compute_encrypter_decrypter" {
  count         = var.enable_bastion_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.current[0].number}@compute-system.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "additional_encrypter_decrypters" {
  for_each      = var.additional_encrypter_decrypter_members
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = each.value
}
