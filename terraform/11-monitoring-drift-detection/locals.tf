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

  # BigQuery: 1024 chars max (dataset), 1024 chars max (table)
  bq_dataset_monitoring_name  = substr(replace("${local.safe_base_name}_monitoring", "-", "_"), 0, 1024)
  bq_table_predictions_name   = "predictions"
  bq_table_drift_metrics_name = "drift_metrics"
  bq_table_feature_stats_name = "feature_stats"

  # Service Accounts: 30 chars max (before @)
  sa_monitoring_name = substr("${local.safe_base_name}-mon", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  # Pub/Sub: 255 chars max
  pubsub_drift_alerts_topic_name = substr("${local.safe_base_name}-drift-alerts", 0, 255)

  # Cloud Functions: 63 chars max
  function_drift_detector_name = substr("${local.safe_base_name}-detector", 0, 63)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
