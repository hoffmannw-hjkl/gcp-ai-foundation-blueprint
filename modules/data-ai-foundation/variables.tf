variable "project_id" {
  description = "The GCP project ID to deploy data & AI resources into."
  type        = string
}

variable "region" {
  description = "The GCP region for BigQuery dataset and Cloud Storage buckets."
  type        = string
  default     = "europe-west1"
}

variable "dataset_id" {
  description = "The ID of the BigQuery Lakehouse dataset."
  type        = string
  default     = "ai_lakehouse"
}

variable "dataset_friendly_name" {
  description = "Friendly display name for the BigQuery dataset."
  type        = string
  default     = "AI Lakehouse & Vector Store"
}

variable "dataset_description" {
  description = "Description for the BigQuery dataset."
  type        = string
  default     = "Managed BigQuery dataset for AI grounding, vector search, embeddings, and analytics"
}

variable "default_table_expiration_ms" {
  description = "Default table expiration in milliseconds (null for permanent tables)."
  type        = number
  default     = null
}

variable "delete_contents_on_destroy" {
  description = "Whether to delete all tables in the dataset upon terraform destroy."
  type        = bool
  default     = false
}

variable "rag_bucket_name" {
  description = "Name for the RAG documents Cloud Storage bucket. Leave empty for auto-generated name."
  type        = string
  default     = ""
}

variable "artifacts_bucket_name" {
  description = "Name for the AI model artifacts & cache Cloud Storage bucket. Leave empty for auto-generated name."
  type        = string
  default     = ""
}

variable "random_suffix" {
  description = "Optional random suffix to append to default bucket names for collision prevention."
  type        = string
  default     = ""
}

variable "cors_allowed_origins" {
  description = "List of allowed origins for Cloud Storage CORS (e.g. web upload frontends). Set to empty list by default for security."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels to apply to all resources."
  type        = map(string)
  default = {
    tier = "ai-foundation"
  }
}

variable "force_destroy" {
  description = "Whether to allow deleting GCS buckets that contain objects (useful for demo teardown)."
  type        = bool
  default     = false
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID for CMEK encryption on BigQuery and Cloud Storage buckets."
  type        = string
  default     = ""
}

variable "enable_cmek" {
  description = "Explicitly toggle CMEK encryption blocks (avoids unknown-at-plan-time for_each errors when kms_key_name comes from a managed KMS module)."
  type        = bool
  default     = null
}

variable "restrict_default_access" {
  description = "Authoritatively replace default BigQuery dataset ACLs (removing projectReaders/projectWriters) with an explicit google_bigquery_dataset_iam_policy. Do not combine with external google_bigquery_dataset_iam_member resources on the same dataset."
  type        = bool
  default     = false
}

variable "dataset_owner_members" {
  description = "Additional IAM members granted roles/bigquery.dataOwner alongside projectOwners when restrict_default_access is true."
  type        = list(string)
  default     = []
}

variable "dataset_editor_members" {
  description = "IAM members granted roles/bigquery.dataEditor when restrict_default_access is true."
  type        = list(string)
  default     = []
}

variable "dataset_viewer_members" {
  description = "IAM members granted roles/bigquery.dataViewer when restrict_default_access is true."
  type        = list(string)
  default     = []
}

variable "enable_vector_table" {
  description = "Provision a partitioned and clustered BigQuery table for RAG document chunks and Vertex AI FLOAT64 embeddings (compatible with BigQuery VECTOR_SEARCH)."
  type        = bool
  default     = true
}

variable "vector_table_id" {
  description = "Table ID for the BigQuery RAG embeddings vector store inside the AI Lakehouse dataset."
  type        = string
  default     = "rag_embeddings"
}

variable "enable_ingestion_sa" {
  description = "Provision a dedicated least-privilege RAG ingestion and DLP pipeline Service Account separate from the inference/agent runtime SA."
  type        = bool
  default     = true
}

variable "enable_ingestion_dataset_iam" {
  description = "Explicitly toggle dataset-scoped BigQuery IAM member for the ingestion SA (when null, enabled automatically unless restrict_default_access is true; set false when root manages an authoritative google_bigquery_dataset_iam_policy)."
  type        = bool
  default     = null
}

variable "enable_gke_ingestion_workload_identity" {
  description = "Bind the dedicated RAG ingestion Google Service Account to a Kubernetes ServiceAccount via Workload Identity inside this module (requires an existing GKE Workload Identity pool)."
  type        = bool
  default     = false
}

variable "gke_kubernetes_namespace" {
  description = "Kubernetes namespace for the optional RAG ingestion Workload Identity binding."
  type        = string
  default     = "ai-workloads"
}

variable "gke_ingestion_service_account" {
  description = "Kubernetes ServiceAccount name bound to the dedicated RAG ingestion Google Service Account."
  type        = string
  default     = "ai-ingestion-sa"
}

variable "enable_vector_rls" {
  description = "Enforce BigQuery Row-Level Security (RLS) access policies on the rag_embeddings vector store table using allowed_principals."
  type        = bool
  default     = true
}

variable "enable_vector_rls_reader_policy" {
  description = "Provision the filtered reader BigQuery Row-Level Access Policy inside this module for vector_rls_reader_grantees."
  type        = bool
  default     = false
}

variable "vector_rls_reader_grantees" {
  description = "IAM grantees (serviceAccount:..., user:..., group:..., domain:...) subject to allowed_principals BigQuery Row-Level Security filtering."
  type        = list(string)
  default     = []

  validation {
    condition     = !var.enable_vector_rls_reader_policy || length(var.vector_rls_reader_grantees) > 0
    error_message = "vector_rls_reader_grantees must be non-empty when enable_vector_rls_reader_policy is true."
  }
}

variable "vector_rls_admin_grantees" {
  description = "Optional additional IAM grantees granted unfiltered admin row access on rag_embeddings alongside the dedicated ingestion SA."
  type        = list(string)
  default     = []
}

