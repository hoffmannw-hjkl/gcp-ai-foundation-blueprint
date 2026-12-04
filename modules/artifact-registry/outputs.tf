output "repository_id" {
  description = "Short repository ID of the Docker Artifact Registry repository."
  value       = google_artifact_registry_repository.docker_repo.repository_id
}

output "repository_name" {
  description = "Fully qualified resource name of the Docker Artifact Registry repository."
  value       = google_artifact_registry_repository.docker_repo.name
}

output "repository_url" {
  description = "Regional Docker registry URL prefix for pushing and pulling container images."
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.repository_id}"
}

output "immutable_tags_enabled" {
  description = "Whether immutable image tags are enforced on the Docker Artifact Registry repository."
  value       = try(google_artifact_registry_repository.docker_repo.docker_config[0].immutable_tags, false)
}
