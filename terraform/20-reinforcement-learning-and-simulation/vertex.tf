# Vertex AI TensorBoard
resource "google_vertex_ai_tensorboard" "tensorboard" {
  display_name = local.tensorboard_name
  project      = var.project_id
  #   location     = var.region
  region = var.region

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Vertex AI Endpoint for RL Policy Serving
resource "google_vertex_ai_endpoint" "rl_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "RL Policy Endpoint"
  description  = "Endpoint for serving trained RL policy"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: RL Training Jobs are submitted dynamically via API/SDK
# Example training job submission (Python):
#
# job = aiplatform.CustomTrainingJob(
#     display_name="rl-training-job",
#     script_path="train_rl.py",
#     container_uri="us-docker.pkg.dev/vertex-ai/training/tf-gpu.2-11:latest",
#     requirements=["tf-agents"],
# )
#
# job.run(
#     tensorboard=tensorboard.resource_name,
#     service_account=service_account_email,
#     network=network_name,
#     args=[
#         "--replay_buffer_bucket", REPLAY_BUFFER_BUCKET,
#         "--checkpoint_bucket", CHECKPOINT_BUCKET,
#     ]
# )
