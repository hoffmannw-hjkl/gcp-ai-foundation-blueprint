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

output "model_armor_floor_setting_name" {
  description = "Infra-enforced project-level Model Armor floor setting resource name (if enabled)."
  value       = try(module.ai_governance[0].model_armor_floor_setting_name, null)
}

output "swp_gateway_id" {
  description = "Cloud Secure Web Proxy L7 agent egress gateway resource ID (if enable_secure_web_proxy is true)."
  value       = module.networking.swp_gateway_id
}

output "ingestion_service_account_email" {
  description = "Dedicated RAG ingestion and DLP pipeline Service Account email."
  value       = module.data_ai.ingestion_service_account_email
}

output "vector_rls_admin_policy_id" {
  description = "BigQuery Row-Level Access Policy ID for the ingestion pipeline."
  value       = module.data_ai.vector_rls_admin_policy_id
}

output "vector_rls_reader_policy_id" {
  description = "BigQuery Row-Level Access Policy ID for the GKE runtime SA and custom readers."
  value       = try(google_bigquery_row_access_policy.rag_embeddings_runtime_reader[0].policy_id, null)
}
