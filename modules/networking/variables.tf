variable "project_id" {
  description = "The GCP project ID to deploy networking resources into."
  type        = string
}

variable "region" {
  description = "The GCP region for the subnetwork and Cloud NAT."
  type        = string
  default     = "europe-west1"
}

variable "network_name" {
  description = "Name of the VPC network."
  type        = string
  default     = "ai-foundation-vpc"
}

variable "subnet_name" {
  description = "Name of the primary subnetwork."
  type        = string
  default     = "ai-foundation-subnet"
}

variable "subnet_cidr" {
  description = "CIDR range for the primary subnetwork (nodes, VMs, connectors)."
  type        = string
  default     = "10.10.0.0/20"
}

variable "pods_cidr_name" {
  description = "Name of the secondary range for GKE pods."
  type        = string
  default     = "gke-pods"
}

variable "pods_cidr" {
  description = "Secondary IP range CIDR for GKE pods."
  type        = string
  default     = "10.20.0.0/16"
}

variable "services_cidr_name" {
  description = "Name of the secondary range for GKE services."
  type        = string
  default     = "gke-services"
}

variable "services_cidr" {
  description = "Secondary IP range CIDR for GKE services."
  type        = string
  default     = "10.30.0.0/20"
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs on the primary subnet for security auditing."
  type        = bool
  default     = true
}

variable "enable_private_service_access" {
  description = "Allocate an internal IP range and configure Private Service Access peering for Google managed services."
  type        = bool
  default     = true
}

variable "psa_prefix_length" {
  description = "Prefix length for Private Service Access (e.g. 16 for /16 range)."
  type        = number
  default     = 16
}

variable "enable_firewall_logs" {
  description = "Enable Cloud Logging firewall rules telemetry (INCLUDE_ALL_METADATA) on all VPC firewall rules."
  type        = bool
  default     = true
}

variable "nat_log_filter" {
  description = "Cloud NAT logging filter level (ERRORS_ONLY by default for FinOps cost control, ALL for full enterprise audit, or TRANSLATIONS_ONLY)."
  type        = string
  default     = "ERRORS_ONLY"

  validation {
    condition     = contains(["ALL", "ERRORS_ONLY", "TRANSLATIONS_ONLY"], var.nat_log_filter)
    error_message = "nat_log_filter must be ALL, ERRORS_ONLY, or TRANSLATIONS_ONLY."
  }
}

variable "create_iap_firewall_rule" {
  description = "Whether to create the IAP SSH ingress firewall rule inside the networking module (set false when delegating SA-targeted IAP firewall creation to modules/bastion)."
  type        = bool
  default     = true
}

variable "iap_allowed_ports" {
  description = "TCP ports permitted from Google Cloud IAP IP range (default SSH port 22 only; Tinyproxy binds to loopback 127.0.0.1 over IAP SSH tunnel)."
  type        = list(string)
  default     = ["22"]
}

variable "bastion_service_account_email" {
  description = "Optional bastion service account email used as target_service_accounts on the allow_iap firewall rule (falls back to target_tags = [\"allow-iap\"] when empty)."
  type        = string
  default     = ""
}

variable "internal_allowed_tcp_ports" {
  description = "Explicit list of internal TCP ports allowed between VPC primary, pods, and services ranges (excludes SSH port 22 to prevent lateral movement)."
  type        = list(string)
  default     = ["80", "443", "8080", "8443", "5432", "6379", "10250"]
}

variable "internal_allowed_udp_ports" {
  description = "Explicit list of internal UDP ports allowed between VPC primary, pods, and services ranges."
  type        = list(string)
  default     = ["53"]
}

variable "enable_restricted_googleapis_dns" {
  description = "Create a Private Cloud DNS zone for googleapis.com pointing to restricted.googleapis.com (199.36.153.4/30) and a custom VPC route to support VPC Service Controls without public API egress."
  type        = bool
  default     = false
}
