output "network_id" {
  description = "The ID of the created VPC network."
  value       = google_compute_network.vpc.id
}

output "network_name" {
  description = "The name of the created VPC network."
  value       = google_compute_network.vpc.name
}

output "network_self_link" {
  description = "The URI of the created VPC network."
  value       = google_compute_network.vpc.self_link
}

output "subnet_id" {
  description = "The ID of the primary subnet."
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_name" {
  description = "The name of the primary subnet."
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_self_link" {
  description = "The URI of the primary subnet."
  value       = google_compute_subnetwork.subnet.self_link
}

output "subnet_cidr" {
  description = "The primary IPv4 CIDR range of the subnet."
  value       = google_compute_subnetwork.subnet.ip_cidr_range
}

output "pods_secondary_range_name" {
  description = "Name of the secondary range for GKE pods."
  value       = var.pods_cidr_name
}

output "services_secondary_range_name" {
  description = "Name of the secondary range for GKE services."
  value       = var.services_cidr_name
}

output "router_name" {
  description = "Name of the Cloud Router."
  value       = google_compute_router.router.name
}

output "nat_name" {
  description = "Name of the Cloud NAT gateway."
  value       = google_compute_router_nat.nat.name
}

output "nat_log_filter" {
  description = "Active Cloud NAT logging filter level."
  value       = google_compute_router_nat.nat.log_config[0].filter
}

output "private_service_access_enabled" {
  description = "Whether Private Service Access (/16 range and VPC peering) is provisioned."
  value       = length(google_service_networking_connection.psa_connection) > 0
}

output "restricted_dns_zone_name" {
  description = "Name of the Private Cloud DNS zone for restricted.googleapis.com (if enabled)."
  value       = try(google_dns_managed_zone.restricted_googleapis[0].name, null)
}

output "restricted_googleapis_cname_rrdatas" {
  description = "CNAME record targets for *.googleapis.com in the private restricted DNS zone."
  value       = try(google_dns_record_set.restricted_googleapis_cname[0].rrdatas, [])
}

output "restricted_googleapis_a_rrdatas" {
  description = "A record VIPs for restricted.googleapis.com in the private restricted DNS zone."
  value       = try(google_dns_record_set.restricted_googleapis_a[0].rrdatas, [])
}

output "restricted_googleapis_route_dest_range" {
  description = "Destination CIDR range of the custom VPC route for restricted.googleapis.com."
  value       = try(google_compute_route.restricted_googleapis[0].dest_range, null)
}

output "swp_gateway_id" {
  description = "Resource ID of the Cloud Secure Web Proxy gateway (if enable_secure_web_proxy is true)."
  value       = try(google_network_services_gateway.swp_gateway[0].id, null)
}

output "swp_gateway_addresses" {
  description = "Allocated internal IP addresses of the Cloud Secure Web Proxy gateway."
  value       = try(google_network_services_gateway.swp_gateway[0].addresses, [])
}

output "swp_policy_id" {
  description = "Resource ID of the Cloud Secure Web Proxy gateway security policy."
  value       = try(google_network_security_gateway_security_policy.swp_policy[0].id, null)
}

output "swp_url_list_id" {
  description = "Resource ID of the approved L7 AI egress URL list."
  value       = try(google_network_security_url_lists.agent_egress_allowlist[0].id, null)
}

output "swp_proxy_subnet_id" {
  description = "Resource ID of the dedicated REGIONAL_MANAGED_PROXY subnetwork for SWP."
  value       = try(google_compute_subnetwork.swp_proxy_only[0].id, null)
}

output "swp_config" {
  description = "Structured inspection view of the Cloud Secure Web Proxy configuration (null when disabled)."
  value = var.enable_secure_web_proxy ? {
    proxy_subnet_purpose                 = google_compute_subnetwork.swp_proxy_only[0].purpose
    proxy_subnet_role                    = google_compute_subnetwork.swp_proxy_only[0].role
    gateway_type                         = google_network_services_gateway.swp_gateway[0].type
    gateway_routing_mode                 = google_network_services_gateway.swp_gateway[0].routing_mode
    delete_swg_autogen_router_on_destroy = google_network_services_gateway.swp_gateway[0].delete_swg_autogen_router_on_destroy
    allow_rule_priority                  = google_network_security_gateway_security_policy_rule.allow_approved_ai_egress[0].priority
    allow_rule_profile                   = google_network_security_gateway_security_policy_rule.allow_approved_ai_egress[0].basic_profile
    deny_rule_priority                   = google_network_security_gateway_security_policy_rule.deny_all_default[0].priority
    deny_rule_profile                    = google_network_security_gateway_security_policy_rule.deny_all_default[0].basic_profile
    allowed_urls                         = google_network_security_url_lists.agent_egress_allowlist[0].values
  } : null
}
