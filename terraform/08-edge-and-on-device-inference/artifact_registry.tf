# Artifact Registry for Edge Containers
resource "google_artifact_registry_repository" "edge_containers" {
  repository_id = local.artifact_registry_name
  location      = var.region
  project       = var.project_id
  format        = "DOCKER"
  description   = "Container images for edge agents"

  labels = local.common_labels
}
