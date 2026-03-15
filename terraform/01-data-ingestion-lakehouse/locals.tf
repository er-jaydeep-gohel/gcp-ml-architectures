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
  # Format: [project]-[env]-[cloud]-[region]-[app]
  base_name = "${var.project_name}-${var.environment}-${var.cloud}-${local.region_short}-${var.app_name}"

  # Safe base name (lowercase, alphanumeric, hyphens, underscores)
  safe_base_name = lower(replace(local.base_name, "/[^a-zA-Z0-9-_]/", ""))

  # Resource Naming (with GCP length limits)

  # GCS Buckets: 63 chars max, globally unique
  bucket_raw_name       = substr("${local.safe_base_name}-raw-${var.project_id}", 0, 63)
  bucket_processed_name = substr("${local.safe_base_name}-processed-${var.project_id}", 0, 63)
  bucket_curated_name   = substr("${local.safe_base_name}-curated-${var.project_id}", 0, 63)
  bucket_dlq_name       = substr("${local.safe_base_name}-dlq-${var.project_id}", 0, 63)
  bucket_dataflow_name  = substr("${local.safe_base_name}-dataflow-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max for dataset, 1024 for table
  bq_dataset_raw_name        = substr(replace("${local.safe_base_name}_raw", "-", "_"), 0, 1024)
  bq_dataset_curated_name    = substr(replace("${local.safe_base_name}_curated", "-", "_"), 0, 1024)
  bq_table_events_name       = "events"
  bq_table_transactions_name = "transactions"

  # Pub/Sub: 255 chars max
  pubsub_topic_events_name = substr("${local.safe_base_name}-events", 0, 255)
  pubsub_topic_dlq_name    = substr("${local.safe_base_name}-dlq", 0, 255)
  pubsub_subscription_name = substr("${local.safe_base_name}-events-sub", 0, 255)

  # Dataflow: 63 chars max
  dataflow_job_batch_name  = substr("${local.safe_base_name}-batch", 0, 63)
  dataflow_job_stream_name = substr("${local.safe_base_name}-stream", 0, 63)

  # Dataplex: 63 chars max
  dataplex_lake_name         = substr("${local.safe_base_name}-lake", 0, 63)
  dataplex_zone_raw_name     = substr("${local.safe_base_name}-raw-zone", 0, 63)
  dataplex_zone_curated_name = substr("${local.safe_base_name}-curated-zone", 0, 63)

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_dataflow_name = substr("${local.safe_base_name}-df", 0, 30)
  sa_composer_name = substr("${local.safe_base_name}-comp", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  # Cloud Composer: 63 chars max
  composer_env_name = substr("${local.safe_base_name}-composer", 0, 63)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
