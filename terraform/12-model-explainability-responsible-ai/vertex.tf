# Vertex AI Endpoint with Explainability
resource "google_vertex_ai_endpoint" "explainable_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "Explainable AI Endpoint"
  description  = "Endpoint with explanations enabled"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: In production, you would upload a model with explainability configuration:
# 
# resource "google_vertex_ai_model" "explainable_model" {
#   display_name = "Explainable Model"
#   location     = var.region
#   project      = var.project_id
#
#   explanation_spec {
#     parameters {
#       sampled_shapley_attribution {
#         path_count = 10
#       }
#     }
#     metadata {
#       inputs {
#         input_tensor_name = "features"
#         encoding          = "IDENTITY"
#         modality          = "numeric"
#       }
#       outputs {
#         output_tensor_name = "predictions"
#       }
#     }
#   }
# }
