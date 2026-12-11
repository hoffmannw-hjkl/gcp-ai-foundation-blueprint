variable "project_id" {
  description = "The GCP project ID to deploy AI Governance resources into."
  type        = string
}

variable "region" {
  description = "Primary GCP region for Model Armor templates and regional Secret Manager replication."
  type        = string
  default     = "europe-west1"
}

variable "model_armor_template_id" {
  description = "Identifier of the Model Armor guardrail template."
  type        = string
  default     = "ai-foundation-guardrail"
}

variable "model_armor_pi_confidence_level" {
  description = "Confidence threshold for Model Armor Prompt Injection and Jailbreak detection."
  type        = string
  default     = "LOW_AND_ABOVE"

  validation {
    condition     = contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], var.model_armor_pi_confidence_level)
    error_message = "model_armor_pi_confidence_level must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE, or HIGH."
  }
}

variable "model_armor_rai_confidence_level" {
  description = "Confidence threshold for Model Armor Responsible AI content safety filters."
  type        = string
  default     = "MEDIUM_AND_ABOVE"

  validation {
    condition     = contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], var.model_armor_rai_confidence_level)
    error_message = "model_armor_rai_confidence_level must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE, or HIGH."
  }
}

variable "model_armor_enforcement_type" {
  description = "Model Armor enforcement mode (INSPECT_ONLY or INSPECT_AND_BLOCK)."
  type        = string
  default     = "INSPECT_AND_BLOCK"

  validation {
    condition     = contains(["INSPECT_ONLY", "INSPECT_AND_BLOCK"], var.model_armor_enforcement_type)
    error_message = "model_armor_enforcement_type must be INSPECT_ONLY or INSPECT_AND_BLOCK."
  }
}

variable "enable_model_armor_floor_setting" {
  description = "Enforce Model Armor baseline floor settings inline at project level across Vertex AI and Google MCP servers regardless of application code."
  type        = bool
  default     = true
}

variable "model_armor_floor_integrated_services" {
  description = "List of Google Cloud AI services covered by project-level Model Armor floor settings (AI_PLATFORM and/or GOOGLE_MCP_SERVER)."
  type        = list(string)
  default     = ["AI_PLATFORM", "GOOGLE_MCP_SERVER"]

  validation {
    condition     = length(var.model_armor_floor_integrated_services) > 0 && alltrue([for s in var.model_armor_floor_integrated_services : contains(["AI_PLATFORM", "GOOGLE_MCP_SERVER"], s)])
    error_message = "model_armor_floor_integrated_services must be a non-empty list containing only AI_PLATFORM and/or GOOGLE_MCP_SERVER."
  }
}

variable "secret_id" {
  description = "Identifier of the baseline Secret Manager secret for AI application configuration."
  type        = string
  default     = "ai-foundation-app-config"
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID (CMEK) for encrypting the Secret Manager secret."
  type        = string
  default     = ""
}

variable "enable_cmek" {
  description = "Explicitly toggle CMEK encryption block (avoids unknown-at-plan-time for_each errors when kms_key_name comes from a managed KMS module)."
  type        = bool
  default     = null
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the Secret Manager secret."
  type        = bool
  default     = false
}

variable "secret_accessor_members" {
  description = "Map of IAM members (keyed by static runtime label such as 'gke' or 'cloudrun') granted roles/secretmanager.secretAccessor."
  type        = map(string)
  default     = {}
}

variable "model_armor_user_members" {
  description = "Map of IAM members (keyed by static runtime label such as 'gke' or 'cloudrun') granted roles/modelarmor.user to sanitize prompts and responses."
  type        = map(string)
  default     = {}
}

variable "enable_vpc_sc" {
  description = "Enable the optional VPC Service Controls perimeter (requires an existing Organization Access Policy ID)."
  type        = bool
  default     = false
}

variable "access_policy_id" {
  description = "Numeric Access Context Manager policy ID for VPC Service Controls (required when enable_vpc_sc = true). Leave empty in Argolis demos without Org Admin."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_vpc_sc || trimspace(var.access_policy_id) != ""
    error_message = "access_policy_id must be non-empty when enable_vpc_sc is true so the VPC-SC perimeter is never silently skipped."
  }
}

variable "vpc_sc_perimeter_name" {
  description = "Short resource name of the VPC Service Controls perimeter."
  type        = string
  default     = "ai_foundation_perimeter"
}

variable "vpc_sc_perimeter_title" {
  description = "Human-readable title of the VPC Service Controls perimeter."
  type        = string
  default     = "AI Foundation Sovereign Perimeter"
}

variable "vpc_sc_dry_run" {
  description = "Deploy the VPC Service Controls perimeter in dry-run spec mode before full enforcement."
  type        = bool
  default     = true
}

variable "vpc_sc_restricted_services" {
  description = "List of Google Cloud APIs protected inside the VPC Service Controls perimeter."
  type        = list(string)
  default = [
    "aiplatform.googleapis.com",
    "bigquery.googleapis.com",
    "storage.googleapis.com",
    "secretmanager.googleapis.com",
    "artifactregistry.googleapis.com",
    "cloudkms.googleapis.com",
    "discoveryengine.googleapis.com",
    "modelarmor.googleapis.com",
    "logging.googleapis.com",
  ]
}

variable "vpc_sc_vpc_accessible_services" {
  description = "Services reachable from inside the VPC when vpc_accessible_services restriction is enabled (includes RESTRICTED-SERVICES plus core runtime control-plane & observability APIs to avoid enforced-mode self-lockout)."
  type        = list(string)
  default = [
    "RESTRICTED-SERVICES",
    "monitoring.googleapis.com",
    "container.googleapis.com",
    "run.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
  ]
}

variable "vpc_sc_access_levels" {
  description = "Optional list of Access Context Manager access level resource names allowed to cross the VPC-SC perimeter (required before disabling vpc_sc_dry_run)."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Resource labels attached to Model Armor and Secret Manager resources."
  type        = map(string)
  default     = {}
}

variable "enable_agent_engine_staging" {
  description = "Provision a regional, CMEK-capable GCS staging bucket for Vertex AI Agent Engine / ADK deployments."
  type        = bool
  default     = true
}

variable "agent_engine_staging_bucket_name" {
  description = "Optional explicit name for the Vertex AI Agent Engine staging GCS bucket (auto-generated when empty)."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Allow deleting the Agent Engine staging GCS bucket even when it contains staged artifacts (useful for demo teardown)."
  type        = bool
  default     = false
}

variable "enable_pt_smoothing_queue" {
  description = "Provision a Cloud Tasks rate-smoothing queue to protect Vertex AI Provisioned Throughput (PT) quotas against bursty agent traffic."
  type        = bool
  default     = true
}

variable "pt_queue_name" {
  description = "Name of the Cloud Tasks queue used for Vertex AI Provisioned Throughput burst smoothing."
  type        = string
  default     = "ai-foundation-pt-smoothing"
}

variable "pt_max_dispatches_per_second" {
  description = "Maximum task dispatches per second enforced by the Vertex AI PT smoothing queue."
  type        = number
  default     = 50

  validation {
    condition     = var.pt_max_dispatches_per_second > 0
    error_message = "pt_max_dispatches_per_second must be strictly greater than 0."
  }
}

variable "pt_max_concurrent_dispatches" {
  description = "Maximum concurrent task dispatches enforced by the Vertex AI PT smoothing queue."
  type        = number
  default     = 20

  validation {
    condition     = var.pt_max_concurrent_dispatches > 0
    error_message = "pt_max_concurrent_dispatches must be strictly greater than 0."
  }
}
