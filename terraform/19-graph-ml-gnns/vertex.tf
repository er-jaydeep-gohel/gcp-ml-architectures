# Vertex AI Endpoint for GNN Inference
resource "google_vertex_ai_endpoint" "gnn_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "GNN Inference Endpoint"
  description  = "Endpoint for Graph Neural Network predictions"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: GNN Training and Model Deployment is done via API/SDK
# This is because GNN training requires custom PyTorch Geometric code
#
# Example GNN training job (via Python SDK):
#
# from google.cloud import aiplatform
#
# aiplatform.init(project=PROJECT_ID, location=REGION)
#
# job = aiplatform.CustomTrainingJob(
#     display_name="gnn_training",
#     container_uri="gcr.io/project/gnn-training:latest",
#     model_serving_container_image_uri="gcr.io/project/gnn-serving:latest"
# )
#
# model = job.run(
#     replica_count=1,
#     machine_type="n1-highmem-8",
#     accelerator_type="NVIDIA_TESLA_T4",
#     accelerator_count=1,
#     args=[
#         "--graph-data-bucket", GRAPH_DATA_BUCKET,
#         "--model-output-bucket", MODELS_BUCKET,
#         "--epochs", "100",
#         "--learning-rate", "0.001"
#     ]
# )
#
# # Deploy model to endpoint
# endpoint = aiplatform.Endpoint(ENDPOINT_ID)
# model.deploy(
#     endpoint=endpoint,
#     deployed_model_display_name="gnn_model",
#     machine_type="n1-standard-4",
#     min_replica_count=1,
#     max_replica_count=10
# )
