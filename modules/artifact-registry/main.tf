terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
    }
  }
}

# ------------------------------------------------------------------------------
# API Enablement (Artifact Registry)
# ------------------------------------------------------------------------------
resource "google_project_service" "artifactregistry" {
  project                    = var.project_id
  service                    = "artifactregistry.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ------------------------------------------------------------------------------
# Regional Docker Artifact Registry Repository (Cleanup Policies + Optional CMEK)
# ------------------------------------------------------------------------------
resource "google_artifact_registry_repository" "docker_repo" {
  project                = var.project_id
  location               = var.region
  repository_id          = var.repository_id
  description            = var.description
  format                 = "DOCKER"
  kms_key_name           = var.kms_key_name != "" ? var.kms_key_name : null
  cleanup_policy_dry_run = var.cleanup_policy_dry_run
  labels                 = var.labels

  docker_config {
    immutable_tags = var.immutable_tags
  }

  cleanup_policies {
    id     = "delete-untagged-old"
    action = "DELETE"
    condition {
      tag_state  = "UNTAGGED"
      older_than = "${var.untagged_retention_days * 86400}s"
    }
  }

  cleanup_policies {
    id     = "keep-recent-versions"
    action = "KEEP"
    most_recent_versions {
      keep_count = var.keep_recent_versions_count
    }
  }

  depends_on = [google_project_service.artifactregistry]
}

# ------------------------------------------------------------------------------
# Resource-Scoped IAM: Artifact Registry Reader for Compute Service Accounts
# ------------------------------------------------------------------------------
resource "google_artifact_registry_repository_iam_member" "readers" {
  for_each   = var.reader_members
  project    = var.project_id
  location   = google_artifact_registry_repository.docker_repo.location
  repository = google_artifact_registry_repository.docker_repo.name
  role       = "roles/artifactregistry.reader"
  member     = each.value
}
