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
