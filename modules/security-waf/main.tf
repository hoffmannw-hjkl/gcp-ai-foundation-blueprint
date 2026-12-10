terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

locals {
  # Scope PDF upload body exclusions strictly to exact POST paths (never prefix-matched
  # or applied to GET/headers/other OWASP rules) to prevent WAF bypasses.
  upload_path_exclusion = length(var.excluded_upload_paths) > 0 ? "!(request.method == 'POST' && (${join(" || ", [for p in var.excluded_upload_paths : "request.path == '${p}'"])})) && " : ""
  iap_member = var.admin_email == "" ? "" : (
    can(regex("^(user|group|serviceAccount|domain):", var.admin_email)) ? var.admin_email : "user:${var.admin_email}"
  )
  cloudrun_iap_additional_members = toset([
    for m in distinct([
      for raw in var.cloudrun_iap_members :
      can(regex("^(user|group|serviceAccount|domain):", raw)) ? raw : "user:${raw}"
      if trimspace(raw) != ""
    ]) : m
    if m != local.iap_member
  ])
  create_cloudrun_https_proxy = (
    var.enable_cloudrun_https_proxy != null ? var.enable_cloudrun_https_proxy : (var.enable_cloudrun_lb && var.domain_name != "")
  ) && var.enable_cloudrun_lb && var.domain_name != "" && var.create_external_ip
}

# ------------------------------------------------------------------------------
# Cloud Armor Security Policy (WAF & DDoS Mitigation)
# ------------------------------------------------------------------------------
resource "google_compute_security_policy" "waf_policy" {
  name        = var.policy_name
  project     = var.project_id
  description = "Cloud Armor Enterprise WAF Policy: OWASP Top 10, Rate Limiting, Adaptive Defense"

  dynamic "adaptive_protection_config" {
    for_each = var.enable_adaptive_protection ? [1] : []
    content {
      layer_7_ddos_defense_config {
        enable          = true
        rule_visibility = "STANDARD"
      }
    }
  }

  # ----------------------------------------------------------------------------
  # Denied IP Ranges (Explicit Blocklist)
  # ----------------------------------------------------------------------------
  dynamic "rule" {
    for_each = length(var.denied_ip_ranges) > 0 ? [1] : []
    content {
      action      = "deny(403)"
      priority    = "1000"
      description = "Explicit blocklist for malicious IP ranges"
      preview     = var.preview_mode

      match {
        versioned_expr = "SRC_IPS_V1"
        config {
          src_ip_ranges = var.denied_ip_ranges
        }
      }
    }
  }

  # ----------------------------------------------------------------------------
  # OWASP Top 10 Rules: Core Rule Set (CRS) v3.3
  #
  # Two cross-cutting adjustments are applied to every rule below:
  #
  #  1. Exact POST path exclusion for /api/documents/upload on body-sensitive
  #     rules only (XSS 2001 & Protocol Attack 2005). Cloud Armor inspects request
  #     bodies, and the binary content of an uploaded PDF reliably trips those two
  #     signatures. SQLi, LFI, RFI, RCE, Scanner Detection, and Session Fixation
  #     remain active on all paths and HTTP methods.
  #
  #  2. SQLi (2000) and XSS (2001) are actively enforced by default (enforce_sqli_xss = true).
  #     Set enforce_sqli_xss = false only in demo/sandbox environments where IAP session cookies
  #     or redirect tokens trigger false positives, unless global preview_mode = true is enabled.
  # ----------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.enable_owasp_rules ? [
      { priority = "2000", expr = "evaluatePreconfiguredExpr('sqli-v33-stable', ['owasp-crs-v030301-id942420-sqli', 'owasp-crs-v030301-id942421-sqli', 'owasp-crs-v030301-id942430-sqli', 'owasp-crs-v030301-id942431-sqli', 'owasp-crs-v030301-id942432-sqli'])", desc = "OWASP CRS: SQL Injection protection", preview = var.preview_mode || !var.enforce_sqli_xss },
      { priority = "2001", expr = "${local.upload_path_exclusion}evaluatePreconfiguredExpr('xss-v33-stable')", desc = "OWASP CRS: Cross-Site Scripting (XSS) protection", preview = var.preview_mode || !var.enforce_sqli_xss },
      { priority = "2002", expr = "evaluatePreconfiguredExpr('lfi-v33-stable')", desc = "OWASP CRS: Local File Inclusion (LFI) protection", preview = var.preview_mode },
      { priority = "2003", expr = "evaluatePreconfiguredExpr('rfi-v33-stable')", desc = "OWASP CRS: Remote File Inclusion (RFI) protection", preview = var.preview_mode },
      { priority = "2004", expr = "evaluatePreconfiguredExpr('rce-v33-stable')", desc = "OWASP CRS: Remote Code Execution (RCE) protection", preview = var.preview_mode },
      { priority = "2005", expr = "${local.upload_path_exclusion}evaluatePreconfiguredExpr('protocolattack-v33-stable')", desc = "OWASP CRS: Protocol Attack protection", preview = var.preview_mode },
      { priority = "2006", expr = "evaluatePreconfiguredExpr('scannerdetection-v33-stable')", desc = "OWASP CRS: Security Scanner Detection", preview = var.preview_mode },
      { priority = "2007", expr = "evaluatePreconfiguredExpr('sessionfixation-v33-stable')", desc = "OWASP CRS: Session Fixation protection", preview = var.preview_mode }
    ] : []

    content {
      action      = "deny(403)"
      priority    = rule.value.priority
      description = rule.value.desc
      preview     = rule.value.preview

      match {
        expr {
          expression = rule.value.expr
        }
      }
    }
  }

  # ----------------------------------------------------------------------------
  # Rate Limiting Rule: Anti-DDoS & Anti-Bruteforce
  # ----------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.enable_rate_limiting ? [1] : []
    content {
      action      = "rate_based_ban"
      priority    = "3000"
      description = "Rate limiting: block IPs exceeding request threshold"
      preview     = var.preview_mode

      match {
        versioned_expr = "SRC_IPS_V1"
        config {
          src_ip_ranges = ["*"]
        }
      }

      rate_limit_options {
        conform_action = "allow"
        exceed_action  = "deny(429)"
        enforce_on_key = "IP"

        rate_limit_threshold {
          count        = var.rate_limit_threshold_count
          interval_sec = var.rate_limit_interval_sec
        }

        ban_threshold {
          count        = var.rate_limit_threshold_count * 2
          interval_sec = var.rate_limit_interval_sec
        }
        ban_duration_sec = var.rate_limit_ban_duration_sec
      }
    }
  }

  # ----------------------------------------------------------------------------
  # Allowed IP Ranges (Explicit Allowlist - evaluated after blocklist, OWASP & rate limiting)
  # ----------------------------------------------------------------------------
  dynamic "rule" {
    for_each = length(var.allowed_ip_ranges) > 0 ? [1] : []
    content {
      action      = "allow"
      priority    = "3500"
      description = "Explicit allowlist for permitted source IP ranges (inspected by WAF rules above)"
      preview     = var.preview_mode

      match {
        versioned_expr = "SRC_IPS_V1"
        config {
          src_ip_ranges = var.allowed_ip_ranges
        }
      }
    }
  }

  # ----------------------------------------------------------------------------
  # Default Rule: Deny non-allowlisted traffic when allowlist is set, else allow
  # ----------------------------------------------------------------------------
  rule {
    action      = length(var.allowed_ip_ranges) > 0 ? "deny(403)" : "allow"
    priority    = "2147483647"
    description = length(var.allowed_ip_ranges) > 0 ? "Default deny rule when explicit IP allowlist is configured" : "Default allow rule for all traffic passing WAF filters"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}

# ------------------------------------------------------------------------------
# Reserved Global External IP (for HTTPS External Load Balancer)
# ------------------------------------------------------------------------------
resource "google_compute_global_address" "ingress_ip" {
  count       = var.create_external_ip ? 1 : 0
  name        = var.ip_name
  project     = var.project_id
  description = "Reserved global external IPv4 address for AI services ingress"
}

# ------------------------------------------------------------------------------
# Google-managed SSL Certificate (Optional: if domain_name is provided)
# ------------------------------------------------------------------------------
resource "google_compute_managed_ssl_certificate" "ssl_cert" {
  count   = var.domain_name != "" ? 1 : 0
  name    = var.ssl_cert_name
  project = var.project_id

  managed {
    domains = [var.domain_name]
  }
}

# ------------------------------------------------------------------------------
# Cloud Run External HTTPS Load Balancer (Serverless NEG + Cloud Armor WAF + IAP)
# ------------------------------------------------------------------------------
resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  count                 = var.enable_cloudrun_lb ? 1 : 0
  name                  = "${var.policy_name}-cloudrun-neg"
  project               = var.project_id
  region                = var.cloudrun_region
  network_endpoint_type = "SERVERLESS"
  description           = "Serverless NEG routing external HTTPS LB traffic to Cloud Run."

  cloud_run {
    service = var.cloudrun_service_name
  }
}

resource "google_compute_backend_service" "cloudrun_backend" {
  count                 = var.enable_cloudrun_lb ? 1 : 0
  name                  = "${var.policy_name}-cloudrun-be"
  project               = var.project_id
  description           = "External Managed HTTPS Backend Service for Cloud Run protected by Cloud Armor WAF and optional IAP."
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  security_policy       = google_compute_security_policy.waf_policy.id

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg[0].id
  }

  iap {
    enabled = var.enable_cloudrun_iap
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}

resource "google_compute_url_map" "cloudrun_url_map" {
  count           = var.enable_cloudrun_lb ? 1 : 0
  name            = "${var.policy_name}-cloudrun-url-map"
  project         = var.project_id
  description     = "URL map routing HTTPS requests to the Cloud Run WAF-protected backend service."
  default_service = google_compute_backend_service.cloudrun_backend[0].id
}

resource "google_compute_target_https_proxy" "cloudrun_https_proxy" {
  count            = local.create_cloudrun_https_proxy ? 1 : 0
  name             = "${var.policy_name}-cloudrun-https-proxy"
  project          = var.project_id
  url_map          = google_compute_url_map.cloudrun_url_map[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.ssl_cert[0].id]
}

resource "google_compute_global_forwarding_rule" "cloudrun_https_rule" {
  count                 = local.create_cloudrun_https_proxy ? 1 : 0
  name                  = "${var.policy_name}-cloudrun-https-rule"
  project               = var.project_id
  target                = google_compute_target_https_proxy.cloudrun_https_proxy[0].id
  port_range            = "443"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.ingress_ip[0].id
}

# ------------------------------------------------------------------------------
# IAM Binding for Zero Trust IAP Web App Access (Optional)
# - Cloud Run LB mode: strictly scoped to the provisioned Backend Service
# - GKE Ingress mode: web-level fallback (backend service created by K8s Ingress)
# ------------------------------------------------------------------------------
resource "google_iap_web_backend_service_iam_member" "cloudrun_iap_accessor" {
  count               = var.enable_cloudrun_lb && var.admin_email != "" ? 1 : 0
  project             = var.project_id
  web_backend_service = google_compute_backend_service.cloudrun_backend[0].name
  role                = "roles/iap.httpsResourceAccessor"
  member              = local.iap_member
}

resource "google_iap_web_backend_service_iam_member" "cloudrun_iap_additional_accessors" {
  for_each            = var.enable_cloudrun_lb ? local.cloudrun_iap_additional_members : toset([])
  project             = var.project_id
  web_backend_service = google_compute_backend_service.cloudrun_backend[0].name
  role                = "roles/iap.httpsResourceAccessor"
  member              = each.value
}

resource "google_iap_web_iam_member" "iap_accessor" {
  count   = !var.enable_cloudrun_lb && var.admin_email != "" ? 1 : 0
  project = var.project_id
  role    = "roles/iap.httpsResourceAccessor"
  member  = local.iap_member
}

