terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

# ------------------------------------------------------------------------------
# VPC Network
# ------------------------------------------------------------------------------
resource "google_compute_network" "vpc" {
  name                    = var.network_name
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  description             = "Core VPC for AI Foundation workloads (Argolis / Well-Architected compliant)"
}

# ------------------------------------------------------------------------------
# Primary Subnet with Secondary Ranges (Argolis compliant: Private Google Access)
# ------------------------------------------------------------------------------
resource "google_compute_subnetwork" "subnet" {
  name                     = var.subnet_name
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = var.pods_cidr_name
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = var.services_cidr_name
    ip_cidr_range = var.services_cidr
  }

  dynamic "log_config" {
    for_each = var.enable_flow_logs ? [1] : []
    content {
      aggregation_interval = "INTERVAL_5_SEC"
      flow_sampling        = 0.5
      metadata             = "INCLUDE_ALL_METADATA"
    }
  }
}

# ------------------------------------------------------------------------------
# Cloud Router & Cloud NAT (Egress without public IPs on VMs/nodes)
# ------------------------------------------------------------------------------
resource "google_compute_router" "router" {
  name    = "${var.network_name}-router"
  project = var.project_id
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "${var.network_name}-nat"
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.router.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = var.nat_log_filter
  }
}

# ------------------------------------------------------------------------------
# Private Service Access (PSA) for Managed Google Services
# ------------------------------------------------------------------------------
resource "google_compute_global_address" "psa_range" {
  count         = var.enable_private_service_access ? 1 : 0
  name          = "${var.network_name}-psa-range"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.psa_prefix_length
  network       = google_compute_network.vpc.id
  description   = "Reserved internal IP block for Private Service Access (Cloud SQL, Vertex AI, etc.)"
}

resource "google_service_networking_connection" "psa_connection" {
  count                   = var.enable_private_service_access ? 1 : 0
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_range[0].name]
}

# ------------------------------------------------------------------------------
# Firewall Rules: Zero Trust & Least Privilege
# ------------------------------------------------------------------------------

# 1. Allow Identity-Aware Proxy (IAP) SSH Tunneling
resource "google_compute_firewall" "allow_iap" {
  count       = var.create_iap_firewall_rule ? 1 : 0
  name        = "${var.network_name}-allow-iap"
  project     = var.project_id
  network     = google_compute_network.vpc.id
  description = "Allow administrative SSH access strictly via Google Identity-Aware Proxy (IAP)"

  allow {
    protocol = "tcp"
    ports    = var.iap_allowed_ports
  }

  # Official Google Cloud IAP IP range
  source_ranges           = ["35.235.240.0/20"]
  target_service_accounts = var.bastion_service_account_email != "" ? [var.bastion_service_account_email] : null
  target_tags             = var.bastion_service_account_email == "" ? ["allow-iap"] : null

  dynamic "log_config" {
    for_each = var.enable_firewall_logs ? [1] : []
    content {
      metadata = "INCLUDE_ALL_METADATA"
    }
  }
}

# 2. Allow Google Cloud Load Balancer Health Checks
resource "google_compute_firewall" "allow_health_checks" {
  name        = "${var.network_name}-allow-health-checks"
  project     = var.project_id
  network     = google_compute_network.vpc.id
  description = "Allow Google Cloud Load Balancers to perform health checks"

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8080", "8443", "10254"]
  }

  # Google Cloud LB health check probe ranges
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = ["gke-node", "load-balanced-backend"]

  dynamic "log_config" {
    for_each = var.enable_firewall_logs ? [1] : []
    content {
      metadata = "INCLUDE_ALL_METADATA"
    }
  }
}

# 3. Allow scoped internal communication within VPC subnet and secondary ranges (excludes SSH 22)
resource "google_compute_firewall" "allow_internal" {
  name        = "${var.network_name}-allow-internal"
  project     = var.project_id
  network     = google_compute_network.vpc.id
  description = "Allow scoped internal application traffic between primary and secondary ranges in the VPC"

  allow {
    protocol = "icmp"
  }

  dynamic "allow" {
    for_each = length(var.internal_allowed_tcp_ports) > 0 ? [1] : []
    content {
      protocol = "tcp"
      ports    = var.internal_allowed_tcp_ports
    }
  }

  dynamic "allow" {
    for_each = length(var.internal_allowed_udp_ports) > 0 ? [1] : []
    content {
      protocol = "udp"
      ports    = var.internal_allowed_udp_ports
    }
  }

  source_ranges = [
    var.subnet_cidr,
    var.pods_cidr,
    var.services_cidr
  ]

  dynamic "log_config" {
    for_each = var.enable_firewall_logs ? [1] : []
    content {
      metadata = "INCLUDE_ALL_METADATA"
    }
  }
}

# ------------------------------------------------------------------------------
# Private Cloud DNS & VPC Route for restricted.googleapis.com (VPC-SC Support)
# ------------------------------------------------------------------------------
resource "google_project_service" "dns_api" {
  count                      = var.enable_restricted_googleapis_dns ? 1 : 0
  project                    = var.project_id
  service                    = "dns.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_dns_managed_zone" "restricted_googleapis" {
  count       = var.enable_restricted_googleapis_dns ? 1 : 0
  project     = var.project_id
  name        = "${var.network_name}-restricted-googleapis"
  dns_name    = "googleapis.com."
  description = "Private Cloud DNS zone routing *.googleapis.com to restricted.googleapis.com (199.36.153.4/30) for VPC Service Controls."
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.vpc.id
    }
  }

  depends_on = [google_project_service.dns_api]
}

resource "google_dns_record_set" "restricted_googleapis_cname" {
  count        = var.enable_restricted_googleapis_dns ? 1 : 0
  project      = var.project_id
  managed_zone = google_dns_managed_zone.restricted_googleapis[0].name
  name         = "*.googleapis.com."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["restricted.googleapis.com."]
}

resource "google_dns_record_set" "restricted_googleapis_a" {
  count        = var.enable_restricted_googleapis_dns ? 1 : 0
  project      = var.project_id
  managed_zone = google_dns_managed_zone.restricted_googleapis[0].name
  name         = "restricted.googleapis.com."
  type         = "A"
  ttl          = 300
  rrdatas      = ["199.36.153.4", "199.36.153.5", "199.36.153.6", "199.36.153.7"]
}

resource "google_compute_route" "restricted_googleapis" {
  count            = var.enable_restricted_googleapis_dns ? 1 : 0
  project          = var.project_id
  name             = "${var.network_name}-restricted-googleapis-route"
  network          = google_compute_network.vpc.id
  dest_range       = "199.36.153.4/30"
  next_hop_gateway = "default-internet-gateway"
  priority         = 1000
  description      = "Custom VPC route directing restricted.googleapis.com VIPs (199.36.153.4/30) via Google private backbone."
}

# ------------------------------------------------------------------------------
# Optional Cloud Secure Web Proxy (SWP) L7 Agent Egress Control
# ------------------------------------------------------------------------------
resource "google_project_service" "networkservices" {
  count                      = var.enable_secure_web_proxy ? 1 : 0
  project                    = var.project_id
  service                    = "networkservices.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "networksecurity" {
  count                      = var.enable_secure_web_proxy ? 1 : 0
  project                    = var.project_id
  service                    = "networksecurity.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_compute_subnetwork" "swp_proxy_only" {
  count         = var.enable_secure_web_proxy ? 1 : 0
  name          = "${var.network_name}-swp-proxy-only"
  project       = var.project_id
  ip_cidr_range = var.swp_proxy_subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}

resource "google_network_security_url_lists" "agent_egress_allowlist" {
  count       = var.enable_secure_web_proxy ? 1 : 0
  name        = "${var.network_name}-ai-egress-allowlist"
  project     = var.project_id
  location    = var.region
  description = "Approved L7 outbound domains for AI agents and MCP tools"
  values      = var.swp_allowed_urls

  depends_on = [google_project_service.networksecurity]
}

resource "google_network_security_gateway_security_policy" "swp_policy" {
  count       = var.enable_secure_web_proxy ? 1 : 0
  name        = "${var.network_name}-swp-policy"
  project     = var.project_id
  location    = var.region
  description = "Zero-Trust L7 egress policy for AI workloads"

  depends_on = [google_project_service.networksecurity]
}

resource "google_network_security_gateway_security_policy_rule" "allow_approved_ai_egress" {
  count                   = var.enable_secure_web_proxy ? 1 : 0
  name                    = "allow-approved-ai-egress"
  project                 = var.project_id
  location                = var.region
  gateway_security_policy = google_network_security_gateway_security_policy.swp_policy[0].name
  enabled                 = true
  priority                = 1000
  basic_profile           = "ALLOW"
  session_matcher         = "inUrlList(host(), 'projects/${var.project_id}/locations/${var.region}/urlLists/${google_network_security_url_lists.agent_egress_allowlist[0].name}')"
}

resource "google_network_security_gateway_security_policy_rule" "deny_all_default" {
  count                   = var.enable_secure_web_proxy ? 1 : 0
  name                    = "deny-all-default-egress"
  project                 = var.project_id
  location                = var.region
  gateway_security_policy = google_network_security_gateway_security_policy.swp_policy[0].name
  enabled                 = true
  priority                = 65000
  basic_profile           = "DENY"
  session_matcher         = "true"
}

resource "google_network_services_gateway" "swp_gateway" {
  count                                = var.enable_secure_web_proxy ? 1 : 0
  name                                 = "${var.network_name}-swp-gateway"
  project                              = var.project_id
  location                             = var.region
  type                                 = "SECURE_WEB_GATEWAY"
  routing_mode                         = "NEXT_HOP_ROUTING_MODE"
  ports                                = [443]
  network                              = google_compute_network.vpc.id
  subnetwork                           = google_compute_subnetwork.subnet.id
  gateway_security_policy              = google_network_security_gateway_security_policy.swp_policy[0].id
  delete_swg_autogen_router_on_destroy = true
  labels                               = var.labels

  depends_on = [
    google_project_service.networkservices,
    google_compute_subnetwork.swp_proxy_only,
    google_network_security_gateway_security_policy_rule.allow_approved_ai_egress,
    google_network_security_gateway_security_policy_rule.deny_all_default,
  ]
}
