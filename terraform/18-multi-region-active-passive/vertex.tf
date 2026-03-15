# PRIMARY REGION Vertex AI Endpoint
resource "google_vertex_ai_endpoint" "primary" {
  name         = "${local.safe_base_name}-${local.primary_region_short}-endpoint"
  display_name = "Primary Region Endpoint"
  description  = "Primary region endpoint for active-passive deployment"
  location     = var.primary_region
  project      = var.project_id
  network      = google_compute_network.vpc_primary.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key_primary[0].id : null
  }

  labels = merge(local.common_labels, {
    region_role = "primary"
  })
}

# SECONDARY REGION Vertex AI Endpoint
resource "google_vertex_ai_endpoint" "secondary" {
  name         = "${local.safe_base_name}-${local.secondary_region_short}-endpoint"
  display_name = "Secondary Region Endpoint"
  description  = "Secondary region endpoint for active-passive deployment (standby)"
  location     = var.secondary_region
  project      = var.project_id
  network      = google_compute_network.vpc_secondary.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key_secondary[0].id : null
  }

  labels = merge(local.common_labels, {
    region_role = "secondary"
  })
}

# Note: Model deployment to endpoints is done via API/SDK
# Example deployment (via Python SDK):
#
# from google.cloud import aiplatform
#
# # Deploy to primary region
# aiplatform.init(project=PROJECT_ID, location="us-central1")
# model = aiplatform.Model.upload(...)
# endpoint_primary = aiplatform.Endpoint(ENDPOINT_PRIMARY_ID)
# model.deploy(
#     endpoint=endpoint_primary,
#     deployed_model_display_name="fraud-detection-v2",
#     machine_type="n1-standard-4",
#     min_replica_count=1,
#     max_replica_count=10
# )
#
# # Deploy to secondary region
# aiplatform.init(project=PROJECT_ID, location="us-east1")
# model = aiplatform.Model.upload(...)
# endpoint_secondary = aiplatform.Endpoint(ENDPOINT_SECONDARY_ID)
# model.deploy(
#     endpoint=endpoint_secondary,
#     deployed_model_display_name="fraud-detection-v2",
#     machine_type="n1-standard-4",
#     min_replica_count=1,  # Standby mode
#     max_replica_count=10
# )
