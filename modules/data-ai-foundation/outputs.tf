output "dataset_id" {
  description = "The ID of the BigQuery Lakehouse dataset."
  value       = google_bigquery_dataset.ai_dataset.dataset_id
}

output "dataset_name" {
  description = "The friendly name of the BigQuery Lakehouse dataset."
  value       = google_bigquery_dataset.ai_dataset.friendly_name
}

output "rag_bucket_name" {
  description = "Name of the Cloud Storage bucket for RAG documents."
  value       = google_storage_bucket.rag_documents.name
}

output "rag_bucket_url" {
  description = "gs:// URL of the Cloud Storage bucket for RAG documents."
  value       = google_storage_bucket.rag_documents.url
}

output "artifacts_bucket_name" {
  description = "Name of the Cloud Storage bucket for AI artifacts and model cache."
  value       = google_storage_bucket.ai_artifacts.name
}

output "artifacts_bucket_url" {
  description = "gs:// URL of the Cloud Storage bucket for AI artifacts and model cache."
  value       = google_storage_bucket.ai_artifacts.url
}

output "vector_table_id" {
  description = "Table ID of the BigQuery RAG embeddings vector store (if enable_vector_table is true)."
  value       = try(google_bigquery_table.rag_embeddings[0].table_id, null)
}

output "vector_table_fqn" {
  description = "Fully qualified BigQuery table identifier (<project>.<dataset>.<table>) for RAG vector search."
  value       = var.enable_vector_table ? "${var.project_id}.${google_bigquery_dataset.ai_dataset.dataset_id}.${google_bigquery_table.rag_embeddings[0].table_id}" : null
}

output "vector_table_schema" {
  description = "JSON schema of the BigQuery RAG embeddings vector store table (if enable_vector_table is true)."
  value       = try(google_bigquery_table.rag_embeddings[0].schema, null)
}

output "ingestion_service_account_email" {
  description = "Email of the dedicated RAG ingestion and DLP pipeline Service Account (if enable_ingestion_sa is true)."
  value       = try(google_service_account.ingestion_sa[0].email, null)
}

output "ingestion_service_account_name" {
  description = "Resource name of the dedicated RAG ingestion and DLP pipeline Service Account (if enable_ingestion_sa is true)."
  value       = try(google_service_account.ingestion_sa[0].name, null)
}

output "vector_rls_admin_policy_id" {
  description = "Policy ID of the unfiltered BigQuery Row-Level Access Policy for the ingestion pipeline (if enabled)."
  value       = try(google_bigquery_row_access_policy.rag_embeddings_ingestion_admin[0].policy_id, null)
}

output "vector_rls_reader_policy_id" {
  description = "Policy ID of the allowed_principals filtered BigQuery Row-Level Access Policy managed inside this module (if enabled)."
  value       = try(google_bigquery_row_access_policy.rag_embeddings_principal_filter[0].policy_id, null)
}
