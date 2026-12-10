output "log_sink_name" {
  description = "The name of the Cloud Logging sink."
  value       = try(google_logging_project_sink.bq_sink[0].name, null)
}

output "log_sink_writer_identity" {
  description = "The identity of the writer service account for the Cloud Logging sink."
  value       = try(google_logging_project_sink.bq_sink[0].writer_identity, null)
}

output "log_dataset_id" {
  description = "The BigQuery dataset ID where logs are written."
  value       = local.effective_dataset_id
}

output "dashboard_id" {
  description = "The resource ID of the provisioned Cloud Monitoring dashboard."
  value       = try(google_monitoring_dashboard.ai_dashboard[0].id, null)
}

output "high_latency_threshold_ms" {
  description = "Configured P95 backend latency alert threshold in milliseconds (or null when alert_email_address is empty)."
  value       = try(google_monitoring_alert_policy.high_latency[0].conditions[0].condition_threshold[0].threshold_value, null)
}

output "model_armor_blocks_metric_name" {
  description = "Name of the Cloud Logging user-defined metric counting Model Armor blocked prompts and responses (if enable_genai_observability is true)."
  value       = try(google_logging_metric.model_armor_blocks[0].name, null)
}

output "effective_log_filter" {
  description = "Effective Cloud Logging sink filter applied to the BigQuery log sink (including optional VPC flow logs exclusion)."
  value       = local.effective_log_filter
}
