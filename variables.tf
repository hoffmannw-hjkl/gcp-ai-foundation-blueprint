variable "project_id" {
  description = "The Google Cloud project ID."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "The project_id must be a valid GCP project ID (6-30 lowercase letters, digits, or hyphens)."
  }
}

variable "region" {
  description = "Primary GCP region for resources."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "The region must be a valid GCP region identifier (e.g. europe-west1, us-central1)."
  }
}

variable "zone" {
  description = "Primary GCP zone for single-zone compute resources."
  type        = string
  default     = "europe-west1-b"
}

variable "resource_prefix" {
  description = "Base prefix applied to all created resource names."
  type        = string
  default     = "ai-base"
}

variable "enable_random_suffix" {
  description = "Append a collision-resistant random alphanumeric suffix to all resource names and GCS buckets."
  type        = bool
  default     = true
}

variable "random_suffix_length" {
  description = "Length of the random suffix (e.g. 4 for 'a8f2')."
  type        = number
  default     = 4

  validation {
    condition     = var.random_suffix_length >= 2 && var.random_suffix_length <= 8
    error_message = "The random_suffix_length must be between 2 and 8 characters."
  }
}

variable "enable_gke" {
  description = "Provision private GKE Autopilot cluster."
  type        = bool
  default     = true
}

variable "gke_kubernetes_namespace" {
  description = "Kubernetes namespace bound to the GKE Workload Identity Google Service Account (aligned with examples/03-sample-app-manifests)."
  type        = string
  default     = "ai-workloads"
}

variable "gke_kubernetes_service_account" {
  description = "Kubernetes ServiceAccount name bound to the GKE Workload Identity Google Service Account."
  type        = string
  default     = "ai-workload-sa"
}

variable "enable_cloudrun" {
  description = "Provision baseline Cloud Run service with Direct VPC Egress."
  type        = bool
  default     = false
}

variable "enable_bastion" {
  description = "Provision private IAP-only Bastion VM."
  type        = bool
  default     = true
}

variable "enable_waf" {
  description = "Provision Cloud Armor WAF policy (OWASP Top 10 + Rate Limiting)."
  type        = bool
  default     = true
}

variable "waf_enforce_sqli_xss" {
  description = "Actively enforce Cloud Armor OWASP SQLi (2000) and XSS (2001) rules (default true; set false only for Profile A IAP demos)."
  type        = bool
  default     = true
}

variable "allowed_ip_ranges" {
  description = "Optional list of up to 10 CIDR ranges explicitly allowed through Cloud Armor after WAF inspection; when non-empty, default traffic is denied with HTTP 403."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.allowed_ip_ranges) <= 10 && alltrue([for cidr in var.allowed_ip_ranges : can(cidrhost(cidr, 0))])
    error_message = "allowed_ip_ranges supports at most 10 valid IPv4/IPv6 CIDR ranges (e.g. 203.0.113.0/24)."
  }
}

variable "excluded_upload_paths" {
  description = "List of exact POST URL paths excluded from Cloud Armor OWASP XSS/Protocol-Attack body inspection to prevent false positives on binary PDF/document uploads."
  type        = list(string)
  default     = ["/api/documents/upload"]

  validation {
    condition     = alltrue([for p in var.excluded_upload_paths : can(regex("^/[a-zA-Z0-9/_-]+$", p))])
    error_message = "Each excluded upload path must start with '/' and contain only alphanumeric characters, '/', '_', or '-'."
  }
}

variable "enable_observability" {
  description = "Provision Cloud Logging sink to BigQuery and Monitoring dashboard."
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Domain name for Google-managed SSL Certificate (e.g. demo.altostrat.com). Leave empty to skip."
  type        = string
  default     = ""
}

variable "admin_email" {
  description = "IAM principal granted Zero Trust IAP access (accepts bare email prefixed as user:, or explicit user:, group:, serviceAccount:, or domain: member)."
  type        = string
  default     = ""
}

variable "alert_email" {
  description = "Email to receive SRE alert notifications."
  type        = string
  default     = ""
}

variable "labels" {
  description = "Standard labels to attach to all resources."
  type        = map(string)
  default = {
    managed_by  = "terraform"
    environment = "demo"
    framework   = "elevate-spark"
  }
}

variable "billing_account" {
  description = "Google Cloud Billing Account ID (e.g. 012345-678901-ABCDEF). If provided, an automated monthly budget alert is provisioned."
  type        = string
  default     = ""
}

variable "budget_amount" {
  description = "Monthly budget limit for the project (e.g. 100 for $100 demo budget)."
  type        = number
  default     = 100

  validation {
    condition     = var.budget_amount > 0
    error_message = "The budget_amount must be strictly greater than 0."
  }
}

variable "budget_currency" {
  description = "Currency code for the budget alert."
  type        = string
  default     = "USD"
}

variable "enable_backup_dr" {
  description = "Whether to provision the Backup & DR module (WORM compliance vaults and GKE workload backups)."
  type        = bool
  default     = false
}

variable "dr_region" {
  description = "Secondary GCP region for geo-redundant DR vaults."
  type        = string
  default     = "europe-west4"
}

variable "backup_daily_retention_days" {
  description = "Retention duration for daily operational backup vault (in days)."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_daily_retention_days >= 1
    error_message = "Daily backup retention must be at least 1 day."
  }
}

variable "backup_weekly_retention_weeks" {
  description = "Retention duration for weekly geo-redundant DR backup vault (in weeks)."
  type        = number
  default     = 4

  validation {
    condition     = var.backup_weekly_retention_weeks >= 1
    error_message = "Weekly backup retention must be at least 1 week."
  }
}

variable "enable_geo_dr_vault" {
  description = "Whether to provision a cross-region geo-redundant backup vault in dr_region."
  type        = bool
  default     = true
}

variable "gke_backup_delete_lock_days" {
  description = "Minimum number of days during which Backup for GKE backups cannot be deleted (default 0 for sandboxes, recommended 7 for Profile B production)."
  type        = number
  default     = 0

  validation {
    condition     = var.gke_backup_delete_lock_days >= 0 && var.gke_backup_delete_lock_days <= 365
    error_message = "The gke_backup_delete_lock_days must be between 0 and 365 days."
  }
}

variable "gke_backup_retention_locked" {
  description = "Irrevocably lock the Backup for GKE retention policy (when null, automatically enabled if deletion_protection = true and gke_backup_delete_lock_days > 0)."
  type        = bool
  default     = null
}

variable "backup_vault_effective_time" {
  description = "Optional RFC3339 timestamp after which Backup Vault WORM minimum retention becomes irrevocable (recommended for production, leave null in ephemeral sandboxes)."
  type        = string
  default     = null
}

variable "backup_vault_access_restriction" {
  description = "Access restriction on Backup Vaults (WITHIN_PROJECT, WITHIN_ORGANIZATION, UNRESTRICTED, or WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA)."
  type        = string
  default     = "WITHIN_PROJECT"

  validation {
    condition     = contains(["WITHIN_PROJECT", "WITHIN_ORGANIZATION", "UNRESTRICTED", "WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA"], var.backup_vault_access_restriction)
    error_message = "backup_vault_access_restriction must be WITHIN_PROJECT, WITHIN_ORGANIZATION, UNRESTRICTED, or WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA."
  }
}

variable "deletion_protection" {
  description = "Enable deletion protection on stateful compute and data resources (recommended false for demos/sandboxes, true for production)."
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Allow deleting Cloud Storage buckets and BigQuery datasets containing data during terraform destroy (recommended true for demos/sandboxes, false for production)."
  type        = bool
  default     = false
}

variable "kms_key_name" {
  description = "Optional existing Cloud KMS CryptoKey ID (CMEK) for customer-managed encryption. When empty and enable_kms is true, a managed 90-day rotating CMEK key is provisioned."
  type        = string
  default     = ""
}

variable "enable_kms" {
  description = "Provision managed Cloud KMS KeyRing and symmetric CMEK CryptoKey (90-day automatic rotation) wired to GCS and BigQuery when kms_key_name is empty."
  type        = bool
  default     = false
}

variable "kms_rotation_period" {
  description = "Automatic rotation period for the managed Cloud KMS CMEK key in seconds (default: 7776000s = 90 days)."
  type        = string
  default     = "7776000s"

  validation {
    condition     = can(regex("^[0-9]+s$", var.kms_rotation_period))
    error_message = "The kms_rotation_period must be a duration string in seconds (e.g. 7776000s)."
  }
}

variable "enable_artifact_registry" {
  description = "Provision a regional Docker Artifact Registry repository with automated cleanup policies and compute SA reader IAM."
  type        = bool
  default     = true
}

variable "enable_ai_governance" {
  description = "Provision Sovereign AI Governance module (Model Armor guardrails, regional Secret Manager secret, Discovery Engine API, optional VPC-SC)."
  type        = bool
  default     = false
}

variable "enable_vpc_sc" {
  description = "Enable optional VPC Service Controls perimeter inside the AI Governance module (requires access_policy_id != \"\")."
  type        = bool
  default     = false
}

variable "access_policy_id" {
  description = "Numeric Access Context Manager policy ID for VPC Service Controls (required when enable_vpc_sc = true; leave empty in Argolis sandboxes without Org Admin)."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_vpc_sc || trimspace(var.access_policy_id) != ""
    error_message = "access_policy_id must be a non-empty numeric Access Context Manager policy ID when enable_vpc_sc is true."
  }
}

variable "restrict_bigquery_default_access" {
  description = "Authoritatively strip default BigQuery projectReaders/projectWriters ACLs on both the AI Lakehouse and operational logs datasets via google_bigquery_dataset_iam_policy."
  type        = bool
  default     = true
}

variable "bigquery_owner_members" {
  description = "Optional additional IAM members (e.g. group:data-admins@example.com) granted roles/bigquery.dataOwner alongside projectOwners when restrict_bigquery_default_access is true."
  type        = list(string)
  default     = []
}

variable "enable_private_service_access" {
  description = "Allocate a /16 internal IP range and configure Private Service Access peering (when null, automatically enabled when enable_gke = true and disabled for lightweight serverless profiles)."
  type        = bool
  default     = null
}

variable "nat_log_filter" {
  description = "Cloud NAT logging filter level (ERRORS_ONLY by default for FinOps log volume control; set ALL for full Profile B enterprise audit, or TRANSLATIONS_ONLY)."
  type        = string
  default     = "ERRORS_ONLY"

  validation {
    condition     = contains(["ALL", "ERRORS_ONLY", "TRANSLATIONS_ONLY"], var.nat_log_filter)
    error_message = "nat_log_filter must be ALL, ERRORS_ONLY, or TRANSLATIONS_ONLY."
  }
}

variable "high_latency_threshold_ms" {
  description = "P95 backend latency alert threshold in milliseconds for Cloud Monitoring (default 15000ms for GenAI/LLM streaming workloads)."
  type        = number
  default     = 15000

  validation {
    condition     = var.high_latency_threshold_ms > 0
    error_message = "high_latency_threshold_ms must be strictly greater than 0."
  }
}

variable "exclude_vpc_flow_logs" {
  description = "Exclude VPC flow logs from the BigQuery Cloud Logging sink filter (when null, automatically excluded when enable_gke = false to prevent FinOps spend spikes in serverless demos)."
  type        = bool
  default     = null
}

variable "vertex_ai_data_residency" {
  description = "Target Vertex AI data residency boundary for GenAI and Agentic workloads (eu, europe-west1, europe-west4, us, or global)."
  type        = string
  default     = "eu"

  validation {
    condition     = contains(["eu", "europe-west1", "europe-west4", "us", "global"], var.vertex_ai_data_residency)
    error_message = "vertex_ai_data_residency must be one of: eu, europe-west1, europe-west4, us, global."
  }
}

variable "enable_restricted_googleapis_dns" {
  description = "Create a Private Cloud DNS zone for googleapis.com pointing to restricted.googleapis.com (199.36.153.4/30) and a custom VPC route for VPC Service Controls (when null, automatically enabled when enable_vpc_sc = true)."
  type        = bool
  default     = null
}

variable "kms_protection_level" {
  description = "Cloud KMS protection level for generated CMEK key versions (SOFTWARE by default, or HSM for FIPS 140-2 Level 3 hardware-backed keys in regulated environments)."
  type        = string
  default     = "SOFTWARE"

  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.kms_protection_level)
    error_message = "kms_protection_level must be either SOFTWARE or HSM."
  }
}

variable "enable_genai_observability" {
  description = "Enable GenAI observability controls in Cloud Monitoring (Vertex AI dashboard widgets, Model Armor log-based metric, and Model Armor spike alert policy)."
  type        = bool
  default     = true
}

variable "enable_vector_table" {
  description = "Provision the partitioned and clustered BigQuery RAG embeddings vector store table (rag_embeddings) inside the AI Lakehouse dataset."
  type        = bool
  default     = true
}

variable "enable_agent_engine_staging" {
  description = "Provision a regional, CMEK-capable GCS staging bucket for Vertex AI Agent Engine / ADK deployments when enable_ai_governance = true."
  type        = bool
  default     = true
}

variable "enable_pt_smoothing_queue" {
  description = "Provision a Cloud Tasks rate-smoothing queue for Vertex AI Provisioned Throughput burst protection when enable_ai_governance = true."
  type        = bool
  default     = true
}

variable "cloudrun_iap_members" {
  description = "Optional additional IAM principals granted roles/iap.httpsResourceAccessor strictly on the Cloud Run External HTTPS LB backend service (user:, group:, serviceAccount:, or domain:)."
  type        = list(string)
  default     = []
}

variable "enable_model_armor_floor_setting" {
  description = "Enforce Model Armor baseline floor settings inline at project level across Vertex AI and Google MCP servers when enable_ai_governance = true."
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

variable "enable_secure_web_proxy" {
  description = "Deploy an optional regional Cloud Secure Web Proxy (SWP) in NEXT_HOP_ROUTING_MODE with an L7 URL allowlist and default-deny rule to block agentic prompt-injection data exfiltration."
  type        = bool
  default     = false
}

variable "swp_proxy_subnet_cidr" {
  description = "Dedicated /23 proxy-only subnetwork CIDR range for Cloud Secure Web Proxy (REGIONAL_MANAGED_PROXY)."
  type        = string
  default     = "10.10.240.0/23"

  validation {
    condition     = can(cidrnetmask(var.swp_proxy_subnet_cidr))
    error_message = "swp_proxy_subnet_cidr must be a valid IPv4 CIDR block (e.g. 10.10.240.0/23)."
  }
}

variable "swp_allowed_urls" {
  description = "Approved L7 outbound URL/domain patterns permitted through Cloud Secure Web Proxy for AI agents and MCP tools."
  type        = list(string)
  default = [
    "googleapis.com/*",
    "*.googleapis.com/*",
    "pypi.org/*",
    "files.pythonhosted.org/*",
    "github.com/*",
  ]

  validation {
    condition     = length(var.swp_allowed_urls) > 0 && alltrue([for u in var.swp_allowed_urls : can(regex("^[a-zA-Z0-9.*:/_-]+$", u))])
    error_message = "swp_allowed_urls must be a non-empty list of valid URL/domain patterns matching ^[a-zA-Z0-9.*:/_-]+$."
  }
}

variable "enable_ingestion_sa" {
  description = "Provision a dedicated least-privilege RAG ingestion and DLP pipeline Service Account separate from the inference/agent runtime SA."
  type        = bool
  default     = true
}

variable "gke_ingestion_service_account" {
  description = "Kubernetes ServiceAccount name bound to the dedicated RAG ingestion Google Service Account via Workload Identity when enable_gke = true."
  type        = string
  default     = "ai-ingestion-sa"
}

variable "rag_read_only_mode" {
  description = "Restrict inference/agent runtime SAs to read-only RAG access (roles/bigquery.dataViewer and roles/storage.objectViewer). When null, automatically true for Profile B (enable_gke = true) and false for Profile A serverless demos."
  type        = bool
  default     = null
}

variable "enable_vector_rls" {
  description = "Enforce BigQuery Row-Level Security (RLS) access policies on rag_embeddings using allowed_principals."
  type        = bool
  default     = true
}

variable "vector_rls_reader_grantees" {
  description = "Optional additional IAM grantees (serviceAccount:..., user:..., group:..., domain:...) subject to allowed_principals BigQuery Row-Level Security filtering alongside runtime compute SAs."
  type        = list(string)
  default     = []
}

variable "vector_rls_admin_grantees" {
  description = "Optional additional IAM grantees granted unfiltered admin row access on rag_embeddings alongside the dedicated ingestion SA."
  type        = list(string)
  default     = []
}


