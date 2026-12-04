variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Primary GCP region."
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "Primary GCP zone for bastion."
  type        = string
  default     = "europe-west1-b"
}

variable "resource_prefix" {
  description = "Resource prefix."
  type        = string
  default     = "ent-ai"
}

variable "domain_name" {
  description = "Optional domain for SSL certificate."
  type        = string
  default     = ""
}

variable "admin_email" {
  description = "Admin email for IAP access."
  type        = string
  default     = ""
}

variable "enable_kms" {
  description = "Provision managed Cloud KMS CMEK key (90-day automatic rotation) for GCS and BigQuery."
  type        = bool
  default     = true
}

variable "enable_ai_governance" {
  description = "Provision Model Armor guardrails, Secret Manager regional secret, and Discovery Engine API."
  type        = bool
  default     = true
}

variable "enable_vpc_sc" {
  description = "Enable optional VPC Service Controls perimeter (requires access_policy_id)."
  type        = bool
  default     = false
}

variable "access_policy_id" {
  description = "Numeric Access Context Manager policy ID for VPC Service Controls."
  type        = string
  default     = ""
}

variable "deletion_protection" {
  description = "Enable deletion protection on stateful enterprise resources such as GKE and Secret Manager (default true)."
  type        = bool
  default     = true
}
