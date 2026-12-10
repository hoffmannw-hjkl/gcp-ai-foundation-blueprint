variable "project_id" {
  description = "The GCP project ID to deploy Cloud KMS resources into."
  type        = string
}

variable "region" {
  description = "Primary GCP region for the KMS KeyRing and CryptoKey."
  type        = string
  default     = "europe-west1"
}

variable "keyring_name" {
  description = "Name of the Cloud KMS KeyRing."
  type        = string
  default     = "ai-foundation-keyring"
}

variable "key_name" {
  description = "Name of the symmetric Cloud KMS CryptoKey used for CMEK."
  type        = string
  default     = "ai-foundation-cmek"
}

variable "rotation_period" {
  description = "Automatic key rotation period in seconds (default: 7776000s = 90 days)."
  type        = string
  default     = "7776000s"

  validation {
    condition     = can(regex("^[0-9]+s$", var.rotation_period))
    error_message = "rotation_period must be a duration string in seconds (e.g. 7776000s for 90 days)."
  }
}

variable "destroy_scheduled_duration" {
  description = "Duration that key versions remain in DESTROY_SCHEDULED state before permanent destruction (minimum 86400s / 24h, maximum 10368000s / 120d, default 2592000s / 30 days)."
  type        = string
  default     = "2592000s"

  validation {
    condition     = can(regex("^[0-9]+s$", var.destroy_scheduled_duration)) && tonumber(trimsuffix(var.destroy_scheduled_duration, "s")) >= 86400 && tonumber(trimsuffix(var.destroy_scheduled_duration, "s")) <= 10368000
    error_message = "destroy_scheduled_duration must be a duration string in seconds between 86400s (24h) and 10368000s (120d), e.g. 2592000s."
  }
}

variable "protection_level" {
  description = "Protection level for generated key versions (SOFTWARE or HSM)."
  type        = string
  default     = "SOFTWARE"

  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.protection_level)
    error_message = "protection_level must be either SOFTWARE or HSM."
  }
}

variable "enable_artifact_registry_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the Artifact Registry Google-managed service agent."
  type        = bool
  default     = false
}

variable "enable_secret_manager_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the Secret Manager Google-managed service agent."
  type        = bool
  default     = false
}

variable "enable_gke_backup_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the Backup for GKE Google-managed service agent."
  type        = bool
  default     = false
}

variable "enable_gke_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the GKE (container.googleapis.com) Google-managed service agent for application-layer secrets encryption."
  type        = bool
  default     = false
}

variable "enable_cloudrun_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the Cloud Run (run.googleapis.com) Google-managed service agent for CMEK container encryption."
  type        = bool
  default     = false
}

variable "enable_bastion_cmek" {
  description = "Grant roles/cloudkms.cryptoKeyEncrypterDecrypter to the Compute Engine Google-managed service agent (service-<project_number>@compute-system.iam.gserviceaccount.com) for CMEK-encrypted VM boot disks (e.g. Bastion)."
  type        = bool
  default     = false
}

variable "manage_sibling_service_apis" {
  description = "Whether this module enables sibling GCP service APIs (storage, bigquery, artifactregistry, secretmanager, gkebackup, container, run). Keep true for standalone usage; set false in root compositions where sibling modules already manage those google_project_service resources."
  type        = bool
  default     = true
}

variable "additional_encrypter_decrypter_members" {
  description = "Optional map of additional IAM members (keyed by static label) granted roles/cloudkms.cryptoKeyEncrypterDecrypter on the CMEK key."
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "Resource labels attached to the Cloud KMS CryptoKey."
  type        = map(string)
  default     = {}
}
