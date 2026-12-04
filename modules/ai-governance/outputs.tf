output "model_armor_template_id" {
  description = "Short identifier of the Model Armor guardrail template."
  value       = google_model_armor_template.guardrail.template_id
}

output "model_armor_template_name" {
  description = "Fully qualified resource name of the Model Armor guardrail template."
  value       = google_model_armor_template.guardrail.name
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
