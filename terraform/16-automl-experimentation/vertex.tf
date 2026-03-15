# Vertex AI Endpoint for Model Deployment
resource "google_vertex_ai_endpoint" "automl_endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "AutoML Endpoint"
  description  = "Endpoint for AutoML model deployment"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: AutoML training jobs are created via API/SDK, not Terraform
# This is because AutoML jobs are one-time operations, not infrastructure
#
# Example AutoML training job (via Python SDK):
#
# from google.cloud import aiplatform
#
# aiplatform.init(project=PROJECT_ID, location=REGION)
#
# dataset = aiplatform.TabularDataset.create(
#     display_name="customer_churn_dataset",
#     bq_source=f"bq://{PROJECT_ID}.{DATASET_ID}.customer_churn"
# )
#
# job = aiplatform.AutoMLTabularTrainingJob(
#     display_name="customer_churn_automl",
#     optimization_prediction_type="classification",
#     optimization_objective="maximize-au-roc",
#     budget_milli_node_hours=1000  # 1 node-hour
# )
#
# model = job.run(
#     dataset=dataset,
#     target_column="churn",
#     training_fraction_split=0.8,
#     validation_fraction_split=0.1,
#     test_fraction_split=0.1
# )
