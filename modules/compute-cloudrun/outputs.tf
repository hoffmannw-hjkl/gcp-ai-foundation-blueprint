output "service_id" {
  description = "The ID of the Cloud Run service."
  value       = google_cloud_run_v2_service.service.id
}

output "service_name" {
  description = "The name of the Cloud Run service."
  value       = google_cloud_run_v2_service.service.name
}

output "service_uri" {
  description = "The main URL endpoint of the Cloud Run service."
  value       = google_cloud_run_v2_service.service.uri
}

output "service_account_email" {
  description = "The email of the dedicated Cloud Run service account."
  value       = google_service_account.cloudrun_sa.email
}

output "vpc_connector_id" {
  description = "The ID of the VPC Access Connector used by the service."
  value       = local.effective_connector_id
}

output "encryption_key" {
  description = "Cloud KMS CryptoKey ID configured for Cloud Run revision container encryption (or null if Google-managed)."
  value       = google_cloud_run_v2_service.service.template[0].encryption_key
}

output "cpu_idle" {
  description = "Whether request-based CPU throttling outside active requests (cpu_idle) is enabled on the Cloud Run container."
  value       = google_cloud_run_v2_service.service.template[0].containers[0].resources[0].cpu_idle
}

output "rag_bucket_iam_role" {
  description = "Effective IAM role granted to the Cloud Run runtime SA on the RAG documents bucket (roles/storage.objectViewer when rag_read_only_mode is true)."
  value       = try(google_storage_bucket_iam_member.rag_bucket_user[0].role, null)
}

output "dataset_iam_role" {
  description = "Effective IAM role granted by this module to the Cloud Run runtime SA on the BigQuery dataset (null when managed by an authoritative dataset IAM policy)."
  value       = try(google_bigquery_dataset_iam_member.dataset_editor[0].role, null)
}
