output "vpc_network_id" {
  description = "VPC network ID."
  value       = module.networking.network_id
}

output "vpc_network_name" {
  description = "VPC network short name (for Cloud Run Direct VPC Egress)."
  value       = module.networking.network_name
}

output "subnet_id" {
  description = "Primary subnet ID."
  value       = module.networking.subnet_id
}

output "subnet_name" {
  description = "Primary subnet short name (for Cloud Run Direct VPC Egress)."
  value       = module.networking.subnet_name
}

output "restricted_dns_zone_name" {
  description = "Name of the Private Cloud DNS zone routing *.googleapis.com to restricted.googleapis.com (if enabled)."
  value       = module.networking.restricted_dns_zone_name
}

output "swp_gateway_id" {
  description = "Resource ID of the Cloud Secure Web Proxy L7 agent egress gateway (if enable_secure_web_proxy is true)."
  value       = module.networking.swp_gateway_id
}

output "swp_gateway_addresses" {
  description = "Internal IP addresses allocated to the Cloud Secure Web Proxy gateway."
  value       = module.networking.swp_gateway_addresses
}

output "swp_url_list_id" {
  description = "Resource ID of the Cloud Secure Web Proxy approved L7 outbound URL list."
  value       = module.networking.swp_url_list_id
}

output "waf_policy_id" {
  description = "Cloud Armor WAF Security Policy full URI."
  value       = try(module.security_waf[0].security_policy_id, null)
}

output "waf_policy_name" {
  description = "Cloud Armor WAF Security Policy short name (for GKE BackendConfig)."
  value       = try(module.security_waf[0].security_policy_name, null)
}

output "external_ip" {
  description = "Reserved Global External IPv4 address for HTTPS Load Balancing."
  value       = try(module.security_waf[0].external_ip_address, null)
}

output "external_ip_name" {
  description = "Reserved Global External IP resource name (for Kubernetes Ingress annotation)."
  value       = try(module.security_waf[0].external_ip_name, null)
}

output "ssl_certificate_name" {
  description = "Google-managed SSL certificate name (for Kubernetes Ingress annotation)."
  value       = try(module.security_waf[0].ssl_certificate_name, null)
}

output "lakehouse_dataset_id" {
  description = "BigQuery AI Lakehouse Dataset ID."
  value       = module.data_ai.dataset_id
}

output "rag_bucket_name" {
  description = "Name of the GCS Bucket for RAG documents."
  value       = module.data_ai.rag_bucket_name
}

output "rag_bucket_url" {
  description = "GCS Bucket URL for RAG documents."
  value       = module.data_ai.rag_bucket_url
}

output "artifacts_bucket_name" {
  description = "Name of the GCS Bucket for AI artifacts and model cache."
  value       = module.data_ai.artifacts_bucket_name
}

output "artifacts_bucket_url" {
  description = "GCS Bucket URL for AI artifacts and model cache."
  value       = module.data_ai.artifacts_bucket_url
}

output "gke_cluster_name" {
  description = "GKE Autopilot cluster name (if enabled)."
  value       = try(module.gke[0].cluster_name, null)
}

output "gke_cluster_endpoint" {
  description = "GKE Autopilot cluster control plane endpoint (if enabled)."
  value       = try(module.gke[0].cluster_endpoint, null)
}

output "gke_app_service_account_email" {
  description = "Google Service Account email for GKE Workload Identity."
  value       = try(module.gke[0].workload_service_account_email, null)
}

output "gke_kubernetes_namespace" {
  description = "Kubernetes namespace bound to the GKE Workload Identity Google Service Account (if GKE is enabled)."
  value       = var.enable_gke ? var.gke_kubernetes_namespace : null
}

output "gke_kubernetes_service_account" {
  description = "Kubernetes ServiceAccount name bound to the GKE Workload Identity Google Service Account (if GKE is enabled)."
  value       = var.enable_gke ? var.gke_kubernetes_service_account : null
}

output "workload_identity_pool" {
  description = "Workload Identity Pool for GKE IAM bindings."
  value       = "${var.project_id}.svc.id.goog"
}

output "gke_get_credentials_command" {
  description = "Ready-to-run gcloud command to fetch kubeconfig credentials for the private GKE cluster via internal IP."
  value       = var.enable_gke ? "gcloud container clusters get-credentials ${module.gke[0].cluster_name} --region ${var.region} --project ${var.project_id} --internal-ip" : null
}

output "cloudrun_service_name" {
  description = "Cloud Run service name (if enabled)."
  value       = try(module.cloudrun[0].service_name, null)
}

output "cloudrun_service_uri" {
  description = "Cloud Run service URI (if enabled)."
  value       = try(module.cloudrun[0].service_uri, null)
}

output "cloudrun_service_account_email" {
  description = "Dedicated Service Account email for Cloud Run AI service (if enabled)."
  value       = try(module.cloudrun[0].service_account_email, null)
}

output "cloudrun_lb_backend_service_id" {
  description = "External HTTPS Load Balancer Backend Service ID fronting Cloud Run with Cloud Armor WAF & IAP (if enable_cloudrun and enable_waf are true)."
  value       = try(module.security_waf[0].cloudrun_backend_service_id, null)
}

output "cloudrun_https_url" {
  description = "External HTTPS Load Balancer URL fronting Cloud Run (when enable_cloudrun, enable_waf, and domain_name are set)."
  value       = try(module.security_waf[0].cloudrun_https_url, null)
}

output "bastion_ssh_command" {
  description = "Command to connect to the private bastion host via IAP."
  value       = try(module.bastion[0].ssh_iap_command, null)
}

output "monitoring_dashboard_id" {
  description = "Cloud Monitoring dashboard ID."
  value       = try(module.observability[0].dashboard_id, null)
}

output "budget_id" {
  description = "Billing budget resource ID (if enabled)."
  value       = try(module.finops_budget[0].budget_id, null)
}

output "backup_daily_vault_id" {
  description = "Backup and DR daily operational vault ID (if enabled)."
  value       = try(module.backup_dr[0].daily_vault_id, null)
}

output "backup_geo_dr_vault_id" {
  description = "Backup and DR geo-redundant DR vault ID (if enabled)."
  value       = try(module.backup_dr[0].geo_dr_vault_id, null)
}

output "gke_backup_plan_id" {
  description = "Backup for GKE application state plan ID (if enabled)."
  value       = try(module.backup_dr[0].gke_backup_plan_id, null)
}

output "vm_backup_plan_id" {
  description = "Compute Engine VM daily Backup & DR plan ID (if enable_backup_dr and enable_bastion are true)."
  value       = try(module.backup_dr[0].vm_backup_plan_id, null)
}

output "bastion_backup_association_id" {
  description = "Bastion VM Backup & DR plan association ID (if enable_backup_dr and enable_bastion are true)."
  value       = try(module.backup_dr[0].bastion_backup_association_id, null)
}

output "project_id" {
  description = "Google Cloud Project ID."
  value       = var.project_id
}

output "region" {
  description = "Primary Google Cloud Region."
  value       = var.region
}

output "bastion_name" {
  description = "Short name of the bastion host (if enabled)."
  value       = try(module.bastion[0].instance_name, null)
}

output "bastion_zone" {
  description = "Zone of the bastion host (if enabled)."
  value       = var.enable_bastion ? var.zone : null
}

output "kms_keyring_id" {
  description = "Managed Cloud KMS KeyRing resource ID (if enable_kms is true and kms_key_name is empty)."
  value       = try(module.security_kms[0].keyring_id, null)
}

output "kms_crypto_key_id" {
  description = "Effective Cloud KMS CMEK CryptoKey resource ID used for GCS and BigQuery encryption."
  value       = local.effective_kms_key_name != "" ? local.effective_kms_key_name : null
}

output "artifact_registry_repository_id" {
  description = "Short repository ID of the regional Docker Artifact Registry repository (if enabled)."
  value       = try(module.artifact_registry[0].repository_id, null)
}

output "artifact_registry_repository_url" {
  description = "Regional Docker Artifact Registry URL prefix for container builds and deployments (if enabled)."
  value       = try(module.artifact_registry[0].repository_url, null)
}

output "model_armor_template_name" {
  description = "Fully qualified Model Armor guardrail template resource name (if enable_ai_governance is true)."
  value       = try(module.ai_governance[0].model_armor_template_name, null)
}

output "model_armor_floor_setting_name" {
  description = "Fully qualified resource name of the infra-enforced project-level Model Armor floor setting (if enable_ai_governance and enable_model_armor_floor_setting are true)."
  value       = try(module.ai_governance[0].model_armor_floor_setting_name, null)
}

output "model_armor_floor_integrated_services" {
  description = "Integrated Google Cloud AI services enforced inline by the Model Armor floor setting."
  value       = try(module.ai_governance[0].model_armor_floor_integrated_services, [])
}

output "ai_governance_secret_name" {
  description = "Fully qualified Secret Manager baseline secret resource name (if enable_ai_governance is true)."
  value       = try(module.ai_governance[0].secret_name, null)
}

output "vpc_sc_perimeter_name" {
  description = "Fully qualified VPC Service Controls perimeter name (if enable_ai_governance, enable_vpc_sc, and access_policy_id are set)."
  value       = try(module.ai_governance[0].vpc_sc_perimeter_name, null)
}

output "bigquery_vector_table_id" {
  description = "Table ID of the BigQuery RAG embeddings vector store table."
  value       = module.data_ai.vector_table_id
}

output "bigquery_vector_table_fqn" {
  description = "Fully qualified BigQuery table identifier (<project>.<dataset>.<table>) for RAG vector search."
  value       = module.data_ai.vector_table_fqn
}

output "ingestion_service_account_email" {
  description = "Email of the dedicated RAG ingestion and DLP pipeline Service Account (if enable_ingestion_sa is true)."
  value       = module.data_ai.ingestion_service_account_email
}

output "gke_ingestion_service_account" {
  description = "Kubernetes ServiceAccount name bound to the dedicated RAG ingestion SA via Workload Identity (if enable_gke and enable_ingestion_sa are true)."
  value       = var.enable_gke && var.enable_ingestion_sa ? var.gke_ingestion_service_account : null
}

output "rag_read_only_mode" {
  description = "Whether inference/agent runtime SAs are restricted to read-only RAG access (roles/bigquery.dataViewer and roles/storage.objectViewer)."
  value       = local.effective_rag_read_only_mode
}

output "vector_rls_admin_policy_id" {
  description = "Policy ID of the unfiltered BigQuery Row-Level Access Policy granted to the RAG ingestion pipeline."
  value       = module.data_ai.vector_rls_admin_policy_id
}

output "vector_rls_reader_policy_id" {
  description = "Policy ID of the allowed_principals BigQuery Row-Level Access Policy enforced on runtime compute SAs and custom readers."
  value       = try(google_bigquery_row_access_policy.rag_embeddings_runtime_reader[0].policy_id, null)
}

output "agent_engine_staging_bucket_url" {
  description = "gs:// URL of the Vertex AI Agent Engine staging bucket (if enable_ai_governance is true)."
  value       = try(module.ai_governance[0].agent_engine_staging_bucket_url, null)
}

output "pt_smoothing_queue_id" {
  description = "Fully qualified Cloud Tasks queue ID for Vertex AI Provisioned Throughput burst smoothing (if enable_ai_governance is true)."
  value       = try(module.ai_governance[0].pt_smoothing_queue_id, null)
}

output "model_armor_blocks_metric_name" {
  description = "Name of the Cloud Logging user metric counting Model Armor blocked prompts and responses (if enable_observability is true)."
  value       = try(module.observability[0].model_armor_blocks_metric_name, null)
}

output "agentic_platform_config" {
  description = "Plug-and-play Vertex AI Agent Engine & ADK 2.0 runtime configuration for multi-agent swarms."
  value = {
    project_id               = var.project_id
    region                   = var.region
    vertex_ai_data_residency = var.vertex_ai_data_residency
    vertex_ai_endpoint       = "${var.region}-aiplatform.googleapis.com"
    recommended_models = {
      reasoning = "gemini-4-argon"
      fast      = "gemini-3.8-flash"
      embedding = "gemini-embedding-2"
    }
    lakehouse_dataset_id                  = module.data_ai.dataset_id
    bigquery_vector_table_id              = module.data_ai.vector_table_id
    rag_bucket_name                       = module.data_ai.rag_bucket_name
    artifacts_bucket_name                 = module.data_ai.artifacts_bucket_name
    artifact_registry_url                 = try(module.artifact_registry[0].repository_url, null)
    model_armor_template_name             = try(module.ai_governance[0].model_armor_template_name, null)
    model_armor_floor_setting_name        = try(module.ai_governance[0].model_armor_floor_setting_name, null)
    model_armor_floor_integrated_services = try(module.ai_governance[0].model_armor_floor_integrated_services, [])
    agent_engine_staging_bucket_url       = try(module.ai_governance[0].agent_engine_staging_bucket_url, null)
    pt_smoothing_queue_id                 = try(module.ai_governance[0].pt_smoothing_queue_id, null)
    swp_gateway_id                        = module.networking.swp_gateway_id
    swp_gateway_addresses                 = module.networking.swp_gateway_addresses
    swp_url_list_id                       = module.networking.swp_url_list_id
    ingestion_service_account_email       = module.data_ai.ingestion_service_account_email
    rag_read_only_mode                    = local.effective_rag_read_only_mode
    vector_rls_enabled                    = var.enable_vector_table && var.enable_vector_rls
    workload_identity_pool                = "${var.project_id}.svc.id.goog"
    gke_kubernetes_namespace              = var.enable_gke ? var.gke_kubernetes_namespace : null
    gke_kubernetes_service_account        = var.enable_gke ? var.gke_kubernetes_service_account : null
    gke_ingestion_service_account         = var.enable_gke && var.enable_ingestion_sa ? var.gke_ingestion_service_account : null
  }
}