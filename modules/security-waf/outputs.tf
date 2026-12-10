output "security_policy_id" {
  description = "The ID of the Cloud Armor security policy."
  value       = google_compute_security_policy.waf_policy.id
}

output "security_policy_name" {
  description = "The name of the Cloud Armor security policy."
  value       = google_compute_security_policy.waf_policy.name
}

output "security_policy_self_link" {
  description = "The URI of the Cloud Armor security policy."
  value       = google_compute_security_policy.waf_policy.self_link
}

output "external_ip_address" {
  description = "The reserved global external IP address for HTTPS load balancing."
  value       = try(google_compute_global_address.ingress_ip[0].address, null)
}

output "external_ip_name" {
  description = "The name of the reserved global external IP address."
  value       = try(google_compute_global_address.ingress_ip[0].name, null)
}

output "ssl_certificate_id" {
  description = "The ID of the Google-managed SSL certificate (if created)."
  value       = try(google_compute_managed_ssl_certificate.ssl_cert[0].id, null)
}

output "ssl_certificate_name" {
  description = "The name of the Google-managed SSL certificate (if created)."
  value       = try(google_compute_managed_ssl_certificate.ssl_cert[0].name, null)
}

output "security_policy_rules" {
  description = "Configured rules on the Cloud Armor security policy."
  value       = google_compute_security_policy.waf_policy.rule
}

output "iap_accessor_member" {
  description = "Normalized IAM member granted roles/iap.httpsResourceAccessor (or null when admin_email is empty)."
  value = try(
    google_iap_web_backend_service_iam_member.cloudrun_iap_accessor[0].member,
    try(google_iap_web_iam_member.iap_accessor[0].member, null)
  )
}

output "cloudrun_iap_accessor_member" {
  description = "Normalized IAM member granted resource-scoped roles/iap.httpsResourceAccessor on the Cloud Run backend service (or null if disabled)."
  value       = try(google_iap_web_backend_service_iam_member.cloudrun_iap_accessor[0].member, null)
}

output "cloudrun_neg_id" {
  description = "Resource ID of the Cloud Run Serverless NEG (if enable_cloudrun_lb is true)."
  value       = try(google_compute_region_network_endpoint_group.cloudrun_neg[0].id, null)
}

output "cloudrun_backend_service_id" {
  description = "Resource ID of the Cloud Run External HTTPS Backend Service protected by Cloud Armor WAF (if enable_cloudrun_lb is true)."
  value       = try(google_compute_backend_service.cloudrun_backend[0].id, null)
}

output "cloudrun_backend_service_name" {
  description = "Short name of the Cloud Run External HTTPS Backend Service (if enable_cloudrun_lb is true)."
  value       = try(google_compute_backend_service.cloudrun_backend[0].name, null)
}

output "cloudrun_url_map_id" {
  description = "Resource ID of the Cloud Run External HTTPS Load Balancer URL map (if enable_cloudrun_lb is true)."
  value       = try(google_compute_url_map.cloudrun_url_map[0].id, null)
}

output "cloudrun_https_forwarding_rule_id" {
  description = "Resource ID of the Cloud Run Global HTTPS Forwarding Rule (if enable_cloudrun_lb is true and domain_name is set)."
  value       = try(google_compute_global_forwarding_rule.cloudrun_https_rule[0].id, null)
}

output "cloudrun_https_url" {
  description = "HTTPS URL fronting the Cloud Run service via Cloud Armor WAF & External Load Balancer (when enable_cloudrun_lb is true and domain_name is set)."
  value       = local.create_cloudrun_https_proxy ? "https://${var.domain_name}" : null
}
