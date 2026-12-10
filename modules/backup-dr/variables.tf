variable "project_id" {
  description = "The GCP project ID to deploy Backup and DR resources into."
  type        = string
}

variable "region" {
  description = "Primary GCP region for operational backups."
  type        = string
  default     = "europe-west1"
}

variable "dr_region" {
  description = "Secondary GCP region for geo-redundant DR vaults."
  type        = string
  default     = "europe-west4"
}

variable "vault_prefix" {
  description = "Prefix for backup vault naming."
  type        = string
  default     = "ai-demo"
}

variable "daily_retention_days" {
  description = "Enforced retention lock duration for daily operational vault (in days)."
  type        = number
  default     = 7
}

variable "weekly_retention_weeks" {
  description = "Enforced retention lock duration for weekly geo-redundant vault (in weeks)."
  type        = number
  default     = 4
}

variable "enable_geo_vault" {
  description = "Whether to create a cross-region geo-redundant backup vault in dr_region."
  type        = bool
  default     = true
}

variable "enable_gke_workload_backup" {
  description = "Whether to provision a GKE Backup Plan for Kubernetes application state, secrets and persistent volumes."
  type        = bool
  default     = true
}

variable "gke_cluster_id" {
  description = "The full resource ID of the GKE cluster to protect with Backup for GKE."
  type        = string
  default     = ""
}

variable "gke_backup_cron" {
  description = "Cron schedule for automated GKE application backups."
  type        = string
  default     = "0 2 * * *" # Daily at 02:00 AM UTC
}

variable "gke_backup_retention_days" {
  description = "Retention period for GKE application backups (in days)."
  type        = number
  default     = 30
}

variable "gke_backup_delete_lock_days" {
  description = "Minimum number of days during which GKE backups cannot be deleted (default 0 for sandboxes, recommended 7 for Profile B production)."
  type        = number
  default     = 0

  validation {
    condition     = var.gke_backup_delete_lock_days >= 0 && var.gke_backup_delete_lock_days <= 365
    error_message = "gke_backup_delete_lock_days must be between 0 and 365 days."
  }
}

variable "gke_backup_retention_locked" {
  description = "Irrevocably lock the Backup for GKE retention_policy so delete lock and retention periods cannot be lowered (set true for Profile B production)."
  type        = bool
  default     = false
}

variable "vault_effective_time" {
  description = "Optional RFC3339 timestamp after which the Backup Vault minimum enforced retention becomes irrevocable (WORM lock). Set for production compliance; leave null in ephemeral sandboxes."
  type        = string
  default     = null
}

variable "vault_access_restriction" {
  description = "Access restriction enforced on Backup Vaults (WITHIN_PROJECT, WITHIN_ORGANIZATION, UNRESTRICTED, or WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA)."
  type        = string
  default     = "WITHIN_PROJECT"

  validation {
    condition     = contains(["WITHIN_PROJECT", "WITHIN_ORGANIZATION", "UNRESTRICTED", "WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA"], var.vault_access_restriction)
    error_message = "vault_access_restriction must be WITHIN_PROJECT, WITHIN_ORGANIZATION, UNRESTRICTED, or WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA."
  }
}

variable "vault_force_update" {
  description = "Allow forced updates on Backup Vault properties (default false for immutable production safety)."
  type        = bool
  default     = false
}

variable "kms_key_name" {
  description = "Optional regional Cloud KMS CryptoKey ID (CMEK) to encrypt Backup for GKE backups (including Kubernetes Secrets)."
  type        = string
  default     = ""
}

variable "enable_cmek" {
  description = "Explicitly toggle CMEK encryption block on Backup for GKE (avoids unknown-at-plan-time for_each errors when kms_key_name comes from a managed KMS module)."
  type        = bool
  default     = null
}

variable "enable_bastion_backup" {
  description = "Whether to provision a daily Compute Engine Backup & DR plan and associate it with the Bastion VM."
  type        = bool
  default     = false
}

variable "bastion_instance_id" {
  description = "Full resource ID or self_link of the Compute Engine Bastion instance protected by the Backup & DR plan association when enable_bastion_backup is true."
  type        = string
  default     = ""
}

variable "bastion_zone" {
  description = "GCP zone of the target Bastion instance (expected to reside inside var.region for regional Backup & DR plan association)."
  type        = string
  default     = "europe-west1-b"
}
