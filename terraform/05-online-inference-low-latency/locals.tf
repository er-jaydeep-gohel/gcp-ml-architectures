locals {
  # Region short codes for naming
  region_short_map = {
    "us-central1"     = "usc1"
    "us-east1"        = "use1"
    "us-west1"        = "usw1"
    "europe-west1"    = "euw1"
    "asia-southeast1" = "asse1"
  }

  region_short = lookup(local.region_short_map, var.region, "usc1")

  # Base name configuration
  base_name = "${var.project_name}-${var.environment}-${var.cloud}-${local.region_short}-${var.app_name}"

  # Safe base name (lowercase, alphanumeric, hyphens, underscores)
  safe_base_name = lower(replace(local.base_name, "/[^a-zA-Z0-9-]/", ""))

  # Resource Naming (with GCP length limits)

  # Vertex AI Endpoint: 128 chars max
  endpoint_name = substr("${local.safe_base_name}-endpoint", 0, 128)

  # Artifact Registry: 63 chars max
  artifact_registry_name = substr("${local.safe_base_name}-registry", 0, 63)

  # GCS Buckets: 63 chars max
  bucket_models_name = substr("${local.safe_base_name}-models-${var.project_id}", 0, 63)
  bucket_logs_name   = substr("${local.safe_base_name}-logs-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max for dataset
  bq_dataset_predictions_name = substr(replace("${local.safe_base_name}_predictions", "-", "_"), 0, 1024)
  bq_table_payload_logs_name  = "payload_logs"

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_serving_name = substr("${local.safe_base_name}-serve", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
