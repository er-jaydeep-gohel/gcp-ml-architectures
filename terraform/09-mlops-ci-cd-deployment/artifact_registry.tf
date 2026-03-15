# Artifact Registry Repository
resource "google_artifact_registry_repository" "main" {
  location      = var.region
  repository_id = local.artifact_registry_name
  description   = "Docker repository for ML pipeline and serving containers"
  format        = "DOCKER"
  project       = var.project_id

  docker_config {
    immutable_tags = true
  }

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}
