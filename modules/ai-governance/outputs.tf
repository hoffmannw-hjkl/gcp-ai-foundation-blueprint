output "model_armor_template_id" {
  description = "Short identifier of the Model Armor guardrail template."
  value       = google_model_armor_template.guardrail.template_id
}

output "model_armor_template_name" {
  description = "Fully qualified resource name of the Model Armor guardrail template."
  value       = google_model_armor_template.guardrail.name
}

output "model_armor_floor_setting_name" {
  description = "Fully qualified resource name of the infra-enforced Model Armor project floor setting (if enable_model_armor_floor_setting is true)."
  value       = try(google_model_armor_floorsetting.project_floor[0].name, null)
}

output "model_armor_floor_setting_location" {
  description = "Location of the infra-enforced Model Armor project floor setting (global when enabled)."
  value       = try(google_model_armor_floorsetting.project_floor[0].location, null)
}

output "model_armor_floor_integrated_services" {
  description = "List of integrated AI services enforced by the Model Armor project floor setting."
  value       = try(google_model_armor_floorsetting.project_floor[0].integrated_services, [])
}

output "secret_id" {
  description = "Short identifier of the baseline Secret Manager secret."
  value       = google_secret_manager_secret.ai_app_config.secret_id
}

output "secret_name" {
  description = "Fully qualified resource name of the baseline Secret Manager secret."
  value       = google_secret_manager_secret.ai_app_config.name
}

output "vpc_sc_perimeter_name" {
  description = "Fully qualified resource name of the VPC Service Controls perimeter (if enabled with a valid access_policy_id)."
  value       = try(google_access_context_manager_service_perimeter.ai_perimeter[0].name, null)
}

output "agent_engine_staging_bucket_name" {
  description = "Name of the Vertex AI Agent Engine staging GCS bucket (if enable_agent_engine_staging is true)."
  value       = try(google_storage_bucket.agent_engine_staging[0].name, null)
}

output "agent_engine_staging_bucket_url" {
  description = "gs:// URL of the Vertex AI Agent Engine staging GCS bucket (if enable_agent_engine_staging is true)."
  value       = try(google_storage_bucket.agent_engine_staging[0].url, null)
}

output "pt_smoothing_queue_id" {
  description = "Fully qualified resource ID of the Cloud Tasks queue used for Vertex AI Provisioned Throughput smoothing."
  value       = try(google_cloud_tasks_queue.vertex_pt_smoothing[0].id, null)
}

output "pt_smoothing_queue_name" {
  description = "Short name of the Cloud Tasks queue used for Vertex AI Provisioned Throughput smoothing."
  value       = try(google_cloud_tasks_queue.vertex_pt_smoothing[0].name, null)
}
