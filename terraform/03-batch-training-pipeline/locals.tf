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
  safe_base_name = lower(replace(local.base_name, "/[^a-zA-Z0-9-_]/", ""))

  # Resource Naming (with GCP length limits)

  # Artifact Registry: 63 chars max
  artifact_registry_name = substr("${local.safe_base_name}-registry", 0, 63)

  # GCS Buckets: 63 chars max
  bucket_pipeline_name = substr("${local.safe_base_name}-pipeline-${var.project_id}", 0, 63)
  bucket_models_name   = substr("${local.safe_base_name}-models-${var.project_id}", 0, 63)
  bucket_data_name     = substr("${local.safe_base_name}-data-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max for dataset
  bq_dataset_training_name = substr(replace("${local.safe_base_name}_training", "-", "_"), 0, 1024)
  bq_table_train_data_name = "train_data"
  bq_table_test_data_name  = "test_data"

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_pipeline_name   = substr("${local.safe_base_name}-pipe", 0, 30)
  sa_training_name   = substr("${local.safe_base_name}-train", 0, 30)
  sa_cloudbuild_name = substr("${local.safe_base_name}-build", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  # Cloud Build: 63 chars max
  cloudbuild_trigger_name = substr("${local.safe_base_name}-trigger", 0, 63)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
