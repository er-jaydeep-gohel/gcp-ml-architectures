# Vertex AI Endpoint with Autoscaling (Cost Optimization)
resource "google_vertex_ai_endpoint" "cost_optimized_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "Cost-Optimized Endpoint"
  description  = "Endpoint with autoscaling to zero for cost optimization"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: Vertex AI Training with Spot VMs is configured via API/SDK, not Terraform
# This is because training jobs are one-time operations, not infrastructure
#
# Example Spot VM training job (via Python SDK):
#
# from google.cloud import aiplatform
#
# aiplatform.init(project=PROJECT_ID, location=REGION)
#
# job = aiplatform.CustomTrainingJob(
#     display_name="cost_optimized_training",
#     container_uri="gcr.io/project/training:latest",
#     model_serving_container_image_uri="gcr.io/project/serving:latest"
# )
#
# model = job.run(
#     replica_count=1,
#     machine_type="n1-highmem-8",
#     accelerator_type="NVIDIA_TESLA_T4",
#     accelerator_count=1,
#     reduction_server_replica_count=0,
#     # Cost Optimization: Use Spot VMs
#     spot=True,
#     # Cost Optimization: Enable checkpointing
#     checkpoint_dir=f"gs://{CHECKPOINT_BUCKET}/checkpoints"
# )
#
# # Deploy with autoscaling
# endpoint = aiplatform.Endpoint.create(display_name="cost_optimized_endpoint")
# model.deploy(
#     endpoint=endpoint,
#     deployed_model_display_name="cost_optimized_model",
#     machine_type="n1-standard-2",
#     # Cost Optimization: Autoscale to zero
#     min_replica_count=0,
#     max_replica_count=10,
#     accelerator_type=None
# )
