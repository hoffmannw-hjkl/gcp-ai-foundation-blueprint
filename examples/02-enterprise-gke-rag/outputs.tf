output "cluster_name" {
  description = "GKE Cluster name."
  value       = module.gke.cluster_name
}

output "cluster_endpoint" {
  description = "GKE Cluster endpoint."
  value       = module.gke.cluster_endpoint
}

output "bastion_ssh_command" {
  description = "Command to SSH into bastion host via IAP."
  value       = module.bastion.ssh_iap_command
}

output "external_ip" {
  description = "Reserved external IP for Ingress."
  value       = module.waf.external_ip_address
}

output "lakehouse_dataset" {
  description = "BigQuery Lakehouse dataset ID."
  value       = module.data_ai.dataset_id
}

output "rag_bucket" {
  description = "RAG document bucket URL."
  value       = module.data_ai.rag_bucket_url
}

output "artifact_registry_url" {
  description = "Regional Docker Artifact Registry URL."
  value       = module.artifact_registry.repository_url
}

output "kms_crypto_key_id" {
  description = "Managed Cloud KMS CMEK CryptoKey ID (if enabled)."
  value       = try(module.security_kms[0].crypto_key_id, null)
}

output "model_armor_template_name" {
  description = "Model Armor guardrail template resource name (if enabled)."
  value       = try(module.ai_governance[0].model_armor_template_name, null)
}

output "ai_governance_secret_name" {
  description = "Secret Manager baseline secret resource name (if enabled)."
  value       = try(module.ai_governance[0].secret_name, null)
}

output "restricted_dns_zone_name" {
  description = "Private Cloud DNS zone name for restricted.googleapis.com (if enabled)."
  value       = module.networking.restricted_dns_zone_name
}

output "bigquery_vector_table_fqn" {
  description = "Fully qualified BigQuery RAG embeddings table (<project>.<dataset>.<table>)."
  value       = module.data_ai.vector_table_fqn
}

output "agent_engine_staging_bucket_url" {
  description = "Vertex AI Agent Engine staging GCS bucket URL (if enabled)."
  value       = try(module.ai_governance[0].agent_engine_staging_bucket_url, null)
}

output "pt_smoothing_queue_id" {
  description = "Cloud Tasks queue ID for Vertex AI Provisioned Throughput burst smoothing (if enabled)."
  value       = try(module.ai_governance[0].pt_smoothing_queue_id, null)
}
