output "cluster_id" {
  description = "The ID of the GKE cluster."
  value       = google_container_cluster.cluster.id
}

output "cluster_name" {
  description = "The name of the GKE cluster."
  value       = google_container_cluster.cluster.name
}

output "cluster_endpoint" {
  description = "The IP address of the GKE cluster master endpoint."
  value       = google_container_cluster.cluster.endpoint
}

output "cluster_ca_certificate" {
  description = "The public CA certificate used by the GKE cluster master."
  value       = try(google_container_cluster.cluster.master_auth[0].cluster_ca_certificate, null)
  sensitive   = true
}

output "workload_service_account_email" {
  description = "Email of the Google Service Account configured for GKE Workload Identity."
  value       = google_service_account.workload_sa.email
}

output "workload_service_account_name" {
  description = "Name of the Google Service Account configured for GKE Workload Identity."
  value       = google_service_account.workload_sa.name
}

output "private_endpoint_enabled" {
  description = "Whether the GKE control plane private endpoint is enabled (public endpoint disabled)."
  value       = google_container_cluster.cluster.private_cluster_config[0].enable_private_endpoint
}

output "database_encryption_key_name" {
  description = "Cloud KMS CryptoKey ID configured for GKE application-layer secrets encryption (or null if Google-managed)."
  value       = try(google_container_cluster.cluster.database_encryption[0].key_name, null)
}

output "rag_bucket_iam_role" {
  description = "Effective IAM role granted to the GKE workload SA on the RAG documents bucket (roles/storage.objectViewer when rag_read_only_mode is true)."
  value       = try(google_storage_bucket_iam_member.rag_bucket_user[0].role, null)
}

output "dataset_iam_role" {
  description = "Effective IAM role granted by this module to the GKE workload SA on the BigQuery dataset (null when managed by an authoritative dataset IAM policy)."
  value       = try(google_bigquery_dataset_iam_member.dataset_editor[0].role, null)
}
