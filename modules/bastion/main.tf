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
  use_cmek = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
}

# ------------------------------------------------------------------------------
# Debian 13 Base Image
# ------------------------------------------------------------------------------
data "google_compute_image" "debian_13" {
  family  = "debian-13"
  project = "debian-cloud"
}

# ------------------------------------------------------------------------------
# Dedicated Service Account for Bastion VM
# ------------------------------------------------------------------------------
resource "google_service_account" "bastion_sa" {
  account_id   = "${trim(substr(var.bastion_name, 0, 24), "-")}-sa"
  display_name = "Service Account for IAP Bastion Host"
  project      = var.project_id
}


# ------------------------------------------------------------------------------
# Least-Privilege IAM Roles for Bastion
# ------------------------------------------------------------------------------
resource "google_project_iam_member" "logging_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.bastion_sa.email}"
}

resource "google_project_iam_member" "metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.bastion_sa.email}"
}

# Note: Do NOT grant roles/container.developer (or any GKE admin/workload role) to
# bastion_sa. Human operators authenticate to GKE with their own IAM identities via
# OS Login / gcloud auth login so audit attribution and least privilege are preserved.

# ------------------------------------------------------------------------------
# Private Bastion VM (Argolis Compliant: Zero External IP, OS Login Enforced)
# ------------------------------------------------------------------------------
resource "google_compute_instance" "bastion" {
  name                      = var.bastion_name
  project                   = var.project_id
  zone                      = var.zone
  machine_type              = var.machine_type
  allow_stopping_for_update = true

  tags = concat(["bastion", "allow-iap"], var.extra_tags)

  boot_disk {
    kms_key_self_link = local.use_cmek ? var.kms_key_name : null

    initialize_params {
      image = data.google_compute_image.debian_13.self_link
      size  = 30
      type  = var.boot_disk_type
    }
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  network_interface {
    subnetwork = var.subnet_id
    # IMPORTANT: No access_config block = NO external IP assigned (Argolis policy compliant)
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  metadata_startup_script = <<-EOT
    #!/usr/bin/env bash
    set -euo pipefail

    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y apt-transport-https ca-certificates curl gnupg jq git

    # Configure Tinyproxy strictly on loopback (IAP tunnel forwarding only) if enabled
    if [ "${var.enable_tinyproxy}" = "true" ]; then
      apt-get install -y tinyproxy
      sed -i 's/^Allow /#Allow /g' /etc/tinyproxy/tinyproxy.conf
      sed -i 's/^#Listen .*/Listen 127.0.0.1/' /etc/tinyproxy/tinyproxy.conf
      grep -q '^Listen 127\.0\.0\.1' /etc/tinyproxy/tinyproxy.conf || echo "Listen 127.0.0.1" >> /etc/tinyproxy/tinyproxy.conf
      echo "Allow 127.0.0.1" >> /etc/tinyproxy/tinyproxy.conf
      systemctl restart tinyproxy
      systemctl enable tinyproxy
    fi

    # Install Google Cloud SDK auth plugin & kubectl
    curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg --yes
    echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" > /etc/apt/sources.list.d/google-cloud-sdk.list
    apt-get update
    apt-get install -y google-cloud-cli-gke-gcloud-auth-plugin kubectl
  EOT

  service_account {
    email = google_service_account.bastion_sa.email
    scopes = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring.write",
    ]
  }
}

# ------------------------------------------------------------------------------
# Identity-Based IAP SSH Firewall Rule (Service Account Targeted, No Network Tags)
# ------------------------------------------------------------------------------
resource "google_compute_firewall" "allow_iap_bastion" {
  count       = var.create_iap_firewall_rule ? 1 : 0
  name        = "${var.bastion_name}-allow-iap"
  project     = var.project_id
  network     = var.network_id
  description = "Allow administrative SSH access to the bastion strictly via Google Identity-Aware Proxy (IAP) using SA targeting"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges           = ["35.235.240.0/20"]
  target_service_accounts = [google_service_account.bastion_sa.email]

  dynamic "log_config" {
    for_each = var.enable_firewall_logs ? [1] : []
    content {
      metadata = "INCLUDE_ALL_METADATA"
    }
  }
}
