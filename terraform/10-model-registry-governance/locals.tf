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
  bucket_metadata_name  = substr("${local.safe_base_name}-metadata-${var.project_id}", 0, 63)
  bucket_artifacts_name = substr("${local.safe_base_name}-artifacts-${var.project_id}", 0, 63)

  # BigQuery: 1024 chars max (dataset), 1024 chars max (table)
  bq_dataset_registry_name  = substr(replace("${local.safe_base_name}_registry", "-", "_"), 0, 1024)
  bq_table_models_name      = "models"
  bq_table_versions_name    = "model_versions"
  bq_table_deployments_name = "deployments"
  bq_table_lineage_name     = "lineage"

  # Dataplex: 63 chars max
  dataplex_lake_name = substr("${local.safe_base_name}-lake", 0, 63)
  dataplex_zone_name = substr("${local.safe_base_name}-zone", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_registry_name   = substr("${local.safe_base_name}-reg", 0, 30)
  sa_deployment_name = substr("${local.safe_base_name}-deploy", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_name = substr("${local.safe_base_name}-keyring", 0, 63)
  kms_key_name     = substr("${local.safe_base_name}-key", 0, 63)

  # Pub/Sub: 255 chars max
  pubsub_model_events_topic_name = substr("${local.safe_base_name}-model-events", 0, 255)
  pubsub_approval_topic_name     = substr("${local.safe_base_name}-approvals", 0, 255)

  # Cloud Functions: 63 chars max
  function_approval_name = substr("${local.safe_base_name}-approval", 0, 63)

  # Network
  vpc_name    = "${local.safe_base_name}-vpc"
  subnet_name = "${local.safe_base_name}-subnet"

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    region      = var.region
    managed_by  = "terraform"
  }
}
