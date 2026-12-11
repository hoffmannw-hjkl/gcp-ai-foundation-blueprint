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

variable "gke_kubernetes_namespace" {
  description = "Kubernetes namespace bound to the GKE Workload Identity Google Service Account."
  type        = string
  default     = "ai-workloads"
}

variable "gke_kubernetes_service_account" {
  description = "Kubernetes ServiceAccount name bound to the GKE Workload Identity Google Service Account."
  type        = string
  default     = "ai-workload-sa"
}

variable "kms_protection_level" {
  description = "Cloud KMS protection level for generated CMEK key versions (SOFTWARE by default, or HSM for FIPS 140-2 Level 3 hardware-backed keys)."
  type        = string
  default     = "SOFTWARE"

  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.kms_protection_level)
    error_message = "kms_protection_level must be either SOFTWARE or HSM."
  }
}

variable "enable_restricted_googleapis_dns" {
  description = "Create a Private Cloud DNS zone for googleapis.com pointing to restricted.googleapis.com (199.36.153.4/30) and a custom VPC route (auto-enabled when enable_vpc_sc = true if null)."
  type        = bool
  default     = null
}

variable "enable_model_armor_floor_setting" {
  description = "Enforce Model Armor baseline floor settings inline at project level across Vertex AI and Google MCP servers."
  type        = bool
  default     = true
}

variable "model_armor_floor_integrated_services" {
  description = "Google Cloud AI services covered by Model Armor floor settings (AI_PLATFORM and/or GOOGLE_MCP_SERVER)."
  type        = list(string)
  default     = ["AI_PLATFORM", "GOOGLE_MCP_SERVER"]

  validation {
    condition     = length(var.model_armor_floor_integrated_services) > 0 && alltrue([for s in var.model_armor_floor_integrated_services : contains(["AI_PLATFORM", "GOOGLE_MCP_SERVER"], s)])
    error_message = "model_armor_floor_integrated_services must be a non-empty list containing only AI_PLATFORM and/or GOOGLE_MCP_SERVER."
  }
}

variable "enable_secure_web_proxy" {
  description = "Deploy regional Cloud Secure Web Proxy (SWP) L7 URL allowlist egress gateway for AI agents and MCP tools."
  type        = bool
  default     = false
}

variable "swp_proxy_subnet_cidr" {
  description = "Dedicated /23 proxy-only subnetwork CIDR for Cloud Secure Web Proxy."
  type        = string
  default     = "10.10.240.0/23"
}

variable "swp_allowed_urls" {
  description = "Approved L7 outbound URL/domain patterns permitted through Cloud Secure Web Proxy."
  type        = list(string)
  default = [
    "googleapis.com/*",
    "*.googleapis.com/*",
    "pypi.org/*",
    "files.pythonhosted.org/*",
    "github.com/*",
  ]
}

variable "gke_ingestion_service_account" {
  description = "Kubernetes ServiceAccount name bound to the dedicated RAG ingestion Google Service Account."
  type        = string
  default     = "ai-ingestion-sa"
}

variable "rag_read_only_mode" {
  description = "Restrict the GKE inference/agent runtime SA to read-only RAG access (default true for enterprise GKE)."
  type        = bool
  default     = true
}

variable "enable_vector_rls" {
  description = "Enforce BigQuery Row-Level Security (RLS) access policies on rag_embeddings using allowed_principals."
  type        = bool
  default     = true
}

variable "vector_rls_reader_grantees" {
  description = "Additional IAM grantees subject to allowed_principals BigQuery RLS filtering alongside the GKE runtime SA."
  type        = list(string)
  default     = []
}
