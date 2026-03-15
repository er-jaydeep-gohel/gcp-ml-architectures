# Vertex AI Endpoint for A/B Testing
resource "google_vertex_ai_endpoint" "ab_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "A/B Testing Endpoint"
  description  = "Endpoint with traffic splitting for A/B testing"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: In production, you would deploy multiple model versions to this endpoint:
#
# resource "google_vertex_ai_endpoint_deployed_model" "model_a" {
#   endpoint = google_vertex_ai_endpoint.ab_endpoint.id
#   model    = google_vertex_ai_model.model_a.id
#   
#   traffic_split = {
#     "model_a" = 99
#   }
#
#   dedicated_resources {
#     machine_spec {
#       machine_type = "n1-standard-2"
#     }
#     min_replica_count = 1
#     max_replica_count = 3
#   }
# }
#
# resource "google_vertex_ai_endpoint_deployed_model" "model_b" {
#   endpoint = google_vertex_ai_endpoint.ab_endpoint.id
#   model    = google_vertex_ai_model.model_b.id
#   
#   traffic_split = {
#     "model_b" = 1
#   }
#
#   dedicated_resources {
#     machine_spec {
#       machine_type = "n1-standard-2"
#     }
#     min_replica_count = 1
#     max_replica_count = 3
#   }
# }
