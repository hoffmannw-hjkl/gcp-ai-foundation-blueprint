variable "project_id" {
  description = "The GCP project ID to deploy observability resources into."
  type        = string
}

variable "region" {
  description = "The GCP region for the BigQuery log dataset."
  type        = string
  default     = "europe-west1"
}

variable "enable_log_sink" {
  description = "Enable Cloud Logging sink exporting operational logs to BigQuery."
  type        = bool
  default     = true
}

variable "sink_name" {
  description = "Name of the Cloud Logging project sink."
  type        = string
  default     = "ai-foundation-log-sink"
}

variable "create_log_dataset" {
  description = "Whether to create a dedicated BigQuery dataset for central logs."
  type        = bool
  default     = true
}

variable "log_dataset_name" {
  description = "Name of the BigQuery dataset for logs."
  type        = string
  default     = "ai_foundation_logs"
}

variable "existing_bigquery_dataset_id" {
  description = "Existing BigQuery dataset ID to sink logs to if create_log_dataset is false."
  type        = string
  default     = ""
}

variable "log_filter" {
  description = "Cloud Logging sink filter. Includes strict exclusion of incompatible system schemas (kube-system, gke-gmp-system, jsonPayload.address) to prevent BigQuery table_invalid_schema errors."
  type        = string
  default     = "severity >= DEFAULT AND NOT (jsonPayload.plugins.ipam.ranges:*) AND NOT (resource.type=\"k8s_container\" AND (resource.labels.namespace_name=\"kube-system\" OR resource.labels.namespace_name=\"gke-gmp-system\")) AND NOT (jsonPayload.address:*)"
}

variable "alert_email_address" {
  description = "Optional email address to receive Cloud Monitoring alerts."
  type        = string
  default     = ""
}

variable "enable_dashboard" {
  description = "Whether to provision the Cloud Monitoring dashboard for AI workloads."
  type        = bool
  default     = true
}

variable "dashboard_display_name" {
  description = "Display name for the unified Cloud Monitoring dashboard."
  type        = string
  default     = "🤖 AI Foundation - Cockpit Observabilité & FinOps"
}

variable "force_destroy" {
  description = "Whether to delete dataset contents on destroy (useful for demo teardown)."
  type        = bool
  default     = false
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID (CMEK) for encrypting the BigQuery operational logs dataset."
  type        = string
  default     = ""
}

variable "enable_cmek" {
  description = "Explicitly toggle CMEK encryption block (avoids unknown-at-plan-time for_each errors when kms_key_name comes from a managed KMS module)."
  type        = bool
  default     = null
}

variable "enable_cloudrun_alerts" {
  description = "Whether to provision Cloud Run 5xx error-rate alert policies (recommended when Cloud Run is enabled without an HTTPS Load Balancer)."
  type        = bool
  default     = false
}

variable "restrict_default_access" {
  description = "Authoritatively replace default BigQuery log dataset ACLs (removing projectReaders/projectWriters) using google_bigquery_dataset_iam_policy."
  type        = bool
  default     = true
}

variable "dataset_owner_members" {
  description = "Additional IAM members granted roles/bigquery.dataOwner on the log dataset alongside projectOwners when restrict_default_access is true."
  type        = list(string)
  default     = []
}

variable "dataset_viewer_members" {
  description = "Optional IAM members granted roles/bigquery.dataViewer on the log dataset when restrict_default_access is true."
  type        = list(string)
  default     = []
}

variable "high_latency_threshold_ms" {
  description = "P95 backend latency threshold in milliseconds for the high-latency Cloud Monitoring alert policy (default 15000ms for GenAI/LLM responses)."
  type        = number
  default     = 15000

  validation {
    condition     = var.high_latency_threshold_ms > 0
    error_message = "high_latency_threshold_ms must be strictly greater than 0."
  }
}

variable "enable_genai_observability" {
  description = "Enable GenAI observability controls: Vertex AI dashboard widgets, Model Armor log-based metric, and optional Model Armor spike alert policy."
  type        = bool
  default     = true
}

variable "exclude_vpc_flow_logs" {
  description = "Exclude VPC flow logs from the BigQuery Cloud Logging sink filter to prevent BigQuery ingestion spend spikes in lightweight serverless demos."
  type        = bool
  default     = false
}

variable "model_armor_alert_threshold" {
  description = "Blocked prompt or response count over a 5-minute window triggering a SecOps Model Armor spike alert."
  type        = number
  default     = 5

  validation {
    condition     = var.model_armor_alert_threshold > 0
    error_message = "model_armor_alert_threshold must be strictly greater than 0."
  }
}

