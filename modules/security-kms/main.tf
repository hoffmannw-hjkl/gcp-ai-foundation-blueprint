terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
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

# ------------------------------------------------------------------------------
# Google-Managed Service Agents (GCS & BigQuery)
# ------------------------------------------------------------------------------
data "google_storage_project_service_account" "gcs_account" {
  project = var.project_id
}

data "google_bigquery_default_service_account" "bq_account" {
  project = var.project_id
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
  name            = var.key_name
  key_ring        = google_kms_key_ring.keyring.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = var.rotation_period
  labels          = var.labels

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

resource "google_kms_crypto_key_iam_member" "additional_encrypter_decrypters" {
  for_each      = var.additional_encrypter_decrypter_members
  crypto_key_id = google_kms_crypto_key.cmek_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = each.value
}
