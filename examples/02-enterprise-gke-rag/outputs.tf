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
