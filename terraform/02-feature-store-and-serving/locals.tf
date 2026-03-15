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
  base_name = "${var.project_name}-${var.environment}-${local.region_short}-${var.app_name}"

  # Safe base name (lowercase, alphanumeric, hyphens, underscores)
  safe_base_name = lower(replace(local.base_name, "/[^a-zA-Z0-9-_]/", ""))

  # Resource Naming (with GCP length limits)

  # Vertex AI Feature Store: 60 chars max
  featurestore_name = substr("${local.safe_base_name}-fs", 0, 60)

  # Entity Types: 60 chars max
  entity_user_name    = "user"
  entity_product_name = "product"
  entity_session_name = "session"

  # GCS Buckets: 63 chars max
  bucket_features_name = substr("${local.safe_base_name}-features-${var.project_id}", 0, 63)
  bucket_dataflow_name = substr("${local.safe_base_name}-dataflow-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max for dataset
  bq_dataset_features_name       = substr(replace("${local.safe_base_name}_features", "-", "_"), 0, 1024)
  bq_table_user_features_name    = "user_features"
  bq_table_product_features_name = "product_features"

  # Pub/Sub: 255 chars max
  pubsub_topic_events_name = substr("${local.safe_base_name}-events", 0, 255)
  pubsub_subscription_name = substr("${local.safe_base_name}-events-sub", 0, 255)

  # Dataflow: 63 chars max
  dataflow_job_name = substr("${local.safe_base_name}-stream", 0, 63)

  # VPC: 63 chars max
  vpc_name    = substr("${local.safe_base_name}-vpc", 0, 63)
  subnet_name = substr("${local.safe_base_name}-subnet", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_featurestore_name = substr("${local.safe_base_name}-fs", 0, 30)
  sa_dataflow_name     = substr("${local.safe_base_name}-df", 0, 30)
  sa_serving_name      = substr("${local.safe_base_name}-srv", 0, 30)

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
