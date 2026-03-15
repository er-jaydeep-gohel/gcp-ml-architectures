# Vertex AI Endpoint
resource "google_vertex_ai_endpoint" "main" {
  provider = google-beta

  name         = local.endpoint_name
  display_name = local.endpoint_name
  location     = var.region
  project      = var.project_id

  dynamic "encryption_spec" {
    for_each = var.enable_cmek ? [1] : []
    content {
      kms_key_name = google_kms_crypto_key.key[0].id
    }
  }

  # dynamic "network" {
  #   for_each = var.enable_private_endpoint ? [1] : []
  #   content {
  #     network = google_compute_network.vpc.id
  #   }
  # }

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}
