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

  # GCS Buckets: 63 chars max
  bucket_models_name    = substr("${local.safe_base_name}-models-${var.project_id}", 0, 63)
  bucket_tflite_name    = substr("${local.safe_base_name}-tflite-${var.project_id}", 0, 63)
  bucket_edge_logs_name = substr("${local.safe_base_name}-edge-logs-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max (dataset), 1024 chars max (table)
  bq_dataset_edge_logs_name    = substr(replace("${local.safe_base_name}_edge_logs", "-", "_"), 0, 1024)
  bq_table_inference_logs_name = "inference_logs"
  bq_table_device_metrics_name = "device_metrics"

  # Artifact Registry: 63 chars max
  artifact_registry_name = substr("${local.safe_base_name}-edge-containers", 0, 63)

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_edge_agent_name = substr("${local.safe_base_name}-edge", 0, 30)
  sa_training_name   = substr("${local.safe_base_name}-train", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name     = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name         = substr("${local.safe_base_name}-key", 0, 63)
  kms_signing_key_name = substr("${local.safe_base_name}-signing-key", 0, 63)

  # IoT Core: 256 chars max
  iot_registry_name = substr("${local.safe_base_name}-device-registry", 0, 256)

  # Pub/Sub: 255 chars max
  pubsub_telemetry_topic_name = substr("${local.safe_base_name}-telemetry", 0, 255)
  pubsub_commands_topic_name  = substr("${local.safe_base_name}-commands", 0, 255)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
