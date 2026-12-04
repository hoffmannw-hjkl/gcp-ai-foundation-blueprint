variable "project_id" {
  description = "The GCP project ID to deploy the Artifact Registry repository into."
  type        = string
}

variable "region" {
  description = "Primary GCP region for the Docker Artifact Registry repository."
  type        = string
  default     = "europe-west1"
}

variable "repository_id" {
  description = "Short repository identifier in Artifact Registry."
  type        = string
  default     = "ai-apps"
}

variable "description" {
  description = "Human-readable description of the Docker Artifact Registry repository."
  type        = string
  default     = "Regional Docker registry for AI applications, agents, and serving containers"
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID (CMEK) for encrypting container images at rest."
  type        = string
  default     = ""
}

variable "immutable_tags" {
  description = "Prevent overwriting existing container image tags (recommended true for strict production pipelines)."
  type        = bool
  default     = false
}

variable "cleanup_policy_dry_run" {
  description = "Evaluate cleanup policies in dry-run mode without deleting old untagged images."
  type        = bool
  default     = false
}

variable "untagged_retention_days" {
  description = "Number of days to retain untagged container layers before automatic cleanup."
  type        = number
  default     = 30

  validation {
    condition     = var.untagged_retention_days >= 1
    error_message = "untagged_retention_days must be at least 1 day."
  }
}

variable "keep_recent_versions_count" {
  description = "Minimum number of most recent versions per package preserved by the KEEP cleanup policy."
  type        = number
  default     = 10

  validation {
    condition     = var.keep_recent_versions_count >= 1
    error_message = "keep_recent_versions_count must be at least 1."
  }
}

variable "reader_members" {
  description = "Map of IAM members (keyed by static runtime identifier such as 'gke' or 'cloudrun') granted roles/artifactregistry.reader."
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "Resource labels attached to the Artifact Registry repository."
  type        = map(string)
  default     = {}
}
