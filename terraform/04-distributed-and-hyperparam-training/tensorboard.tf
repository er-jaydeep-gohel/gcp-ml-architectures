# Vertex AI TensorBoard
resource "google_vertex_ai_tensorboard" "main" {
  count = var.enable_tensorboard ? 1 : 0

  provider = google-beta

  display_name = local.tensorboard_name
  region       = var.region
  project      = var.project_id

  dynamic "encryption_spec" {
    for_each = var.enable_cmek ? [1] : []
    content {
      kms_key_name = google_kms_crypto_key.key[0].id
    }
  }

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}
