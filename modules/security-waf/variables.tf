variable "project_id" {
  description = "The GCP project ID to deploy security & WAF resources into."
  type        = string
}

variable "policy_name" {
  description = "Name of the Cloud Armor security policy."
  type        = string
  default     = "ai-foundation-waf-policy"
}

variable "enable_adaptive_protection" {
  description = "Enable Cloud Armor Adaptive Protection (Layer 7 ML DDoS Defense)."
  type        = bool
  default     = true
}

variable "enable_owasp_rules" {
  description = "Enable pre-configured OWASP Top 10 ModSecurity Core Rule Set rules in Cloud Armor."
  type        = bool
  default     = true
}

variable "enable_rate_limiting" {
  description = "Enable rate limiting rule against DDoS and brute-force attacks."
  type        = bool
  default     = true
}

variable "rate_limit_threshold_count" {
  description = "Maximum number of requests allowed per client IP within the interval."
  type        = number
  default     = 120
}

variable "rate_limit_interval_sec" {
  description = "Interval in seconds to evaluate request count (e.g. 60s)."
  type        = number
  default     = 60
}

variable "rate_limit_ban_duration_sec" {
  description = "Duration in seconds to ban/throttle client IP exceeding threshold."
  type        = number
  default     = 300
}

variable "preview_mode" {
  description = "Run WAF rules in preview mode (log matches without dropping traffic). Recommended during initial setup."
  type        = bool
  default     = false
}

variable "enforce_sqli_xss" {
  description = "Actively enforce OWASP SQLi (2000) and XSS (2001) rules instead of preview mode (default true; set false only for Profile A IAP demos)."
  type        = bool
  default     = true
}

variable "allowed_ip_ranges" {
  description = "Optional list of up to 10 CIDR ranges explicitly allowed to access frontends after WAF inspection; when non-empty, the default rule changes to deny(403)."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.allowed_ip_ranges) <= 10 && alltrue([for cidr in var.allowed_ip_ranges : can(cidrhost(cidr, 0))])
    error_message = "allowed_ip_ranges supports at most 10 valid IPv4/IPv6 CIDR ranges (e.g. 203.0.113.0/24)."
  }
}

variable "denied_ip_ranges" {
  description = "Optional list of CIDR ranges explicitly denied."
  type        = list(string)
  default     = []
}

variable "create_external_ip" {
  description = "Allocate a reserved static global IPv4 address for external HTTPS Load Balancing."
  type        = bool
  default     = true
}

variable "ip_name" {
  description = "Name of the global reserved IP address."
  type        = string
  default     = "ai-foundation-global-ip"
}

variable "domain_name" {
  description = "Custom domain name (e.g. demo.altostrat.com or myapp.example.com) for Google-managed SSL Certificate. Leave empty to skip."
  type        = string
  default     = ""
}

variable "ssl_cert_name" {
  description = "Name of the Google-managed SSL certificate resource."
  type        = string
  default     = "ai-foundation-ssl-cert"
}

variable "admin_email" {
  description = "IAM principal granted roles/iap.httpsResourceAccessor for Zero Trust IAP access. Accepts bare email (prefixed with user:) or explicit user:, group:, serviceAccount:, or domain: member."
  type        = string
  default     = ""
}

variable "excluded_upload_paths" {
  description = "List of exact POST URL paths excluded from OWASP XSS/Protocol-Attack body inspection to prevent false positives on binary PDF/document uploads."
  type        = list(string)
  default     = ["/api/documents/upload"]

  validation {
    condition     = alltrue([for p in var.excluded_upload_paths : can(regex("^/[a-zA-Z0-9/_-]+$", p))])
    error_message = "Each excluded upload path must start with '/' and contain only alphanumeric characters, '/', '_', or '-'."
  }
}

variable "enable_cloudrun_lb" {
  description = "Provision an External Application Load Balancer stack (Serverless NEG, Backend Service with Cloud Armor WAF & optional IAP, URL Map, and HTTPS frontend when domain_name is set) fronting a Cloud Run service."
  type        = bool
  default     = false
}

variable "cloudrun_service_name" {
  description = "Name of the target Cloud Run service attached to the Serverless NEG when enable_cloudrun_lb is true."
  type        = string
  default     = ""
}

variable "cloudrun_region" {
  description = "GCP region where the target Cloud Run service and Serverless NEG are located."
  type        = string
  default     = "europe-west1"
}

variable "enable_cloudrun_iap" {
  description = "Enable Identity-Aware Proxy (IAP) on the Cloud Run External HTTPS Load Balancer backend service."
  type        = bool
  default     = true
}

variable "enable_cloudrun_https_proxy" {
  description = "Explicitly toggle Target HTTPS Proxy and Global Forwarding Rule for the Cloud Run LB (when null, automatically enabled if enable_cloudrun_lb is true, domain_name is non-empty, and create_external_ip is true)."
  type        = bool
  default     = null
}

variable "cloudrun_iap_members" {
  description = "Optional additional IAM principals granted roles/iap.httpsResourceAccessor strictly on the Cloud Run LB backend service (accepts bare email prefixed with user:, or explicit user:, group:, serviceAccount:, or domain: member)."
  type        = list(string)
  default     = []
}

