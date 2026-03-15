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

  # GCS Buckets: 63 chars max
  bucket_input_name  = substr("${local.safe_base_name}-input-${var.project_id}", 0, 63)
  bucket_output_name = substr("${local.safe_base_name}-output-${var.project_id}", 0, 63)
  bucket_errors_name = substr("${local.safe_base_name}-errors-${var.project_id}", 0, 63)
  bucket_models_name = substr("${local.safe_base_name}-models-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max (dataset), 1024 chars max (table)
  bq_dataset_input_name  = substr(replace("${local.safe_base_name}_input", "-", "_"), 0, 1024)
  bq_dataset_output_name = substr(replace("${local.safe_base_name}_output", "-", "_"), 0, 1024)
  bq_table_input_name    = "transactions_to_score"
  bq_table_output_name   = "predictions"

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_batch_name     = substr("${local.safe_base_name}-batch", 0, 30)
  sa_function_name  = substr("${local.safe_base_name}-fn", 0, 30)
  sa_scheduler_name = substr("${local.safe_base_name}-sched", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  # Cloud Functions: 63 chars max
  function_name        = substr("${local.safe_base_name}-submit-job", 0, 63)
  function_bucket_name = substr("${local.safe_base_name}-functions-${var.project_id}", 0, 63)

  # Cloud Scheduler: 500 chars max
  scheduler_job_name = substr("${local.safe_base_name}-daily-batch", 0, 500)

  # Pub/Sub: 255 chars max
  pubsub_topic_name        = substr("${local.safe_base_name}-batch-events", 0, 255)
  pubsub_errors_topic_name = substr("${local.safe_base_name}-batch-errors", 0, 255)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
