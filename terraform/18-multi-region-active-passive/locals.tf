locals {
  # Region short codes for naming
  region_short_map = {
    "us-central1"     = "usc1"
    "us-east1"        = "use1"
    "us-west1"        = "usw1"
    "europe-west1"    = "euw1"
    "asia-southeast1" = "asse1"
  }

  primary_region_short   = lookup(local.region_short_map, var.primary_region, "usc1")
  secondary_region_short = lookup(local.region_short_map, var.secondary_region, "use1")

  # Base name configuration
  base_name = "${var.project_name}-${var.environment}-${var.cloud}-${var.app_name}"

  # Safe base name (lowercase, alphanumeric, hyphens, underscores)
  safe_base_name = lower(replace(local.base_name, "/[^a-zA-Z0-9-_]/", ""))

  # Resource Naming (with GCP length limits)

  # BigQuery: 1024 chars max (dataset), 1024 chars max (table)
  bq_dataset_training_name   = substr(replace("${local.safe_base_name}_training", "-", "_"), 0, 1024)
  bq_table_predictions_name  = "predictions"
  bq_table_failover_log_name = "failover_log"

  # GCS Buckets: 63 chars max (multi-region buckets)
  bucket_models_name = substr("${local.safe_base_name}-models-${var.project_id}", 0, 63)

  # Service Accounts: 30 chars max (before @)
  sa_primary_serving_name   = substr("${local.safe_base_name}-pri-srv", 0, 30)
  sa_secondary_serving_name = substr("${local.safe_base_name}-sec-srv", 0, 30)

  # Cloud KMS: 63 chars max
  kms_keyring_primary_name   = substr("${local.safe_base_name}-${local.primary_region_short}-kr", 0, 63)
  kms_key_primary_name       = substr("${local.safe_base_name}-${local.primary_region_short}-key", 0, 63)
  kms_keyring_secondary_name = substr("${local.safe_base_name}-${local.secondary_region_short}-kr", 0, 63)
  kms_key_secondary_name     = substr("${local.safe_base_name}-${local.secondary_region_short}-key", 0, 63)

  # VPC: 63 chars max
  vpc_primary_name   = substr("${local.safe_base_name}-${local.primary_region_short}-vpc", 0, 63)
  vpc_secondary_name = substr("${local.safe_base_name}-${local.secondary_region_short}-vpc", 0, 63)

  subnet_primary_name   = substr("${local.safe_base_name}-${local.primary_region_short}-subnet", 0, 63)
  subnet_secondary_name = substr("${local.safe_base_name}-${local.secondary_region_short}-subnet", 0, 63)

  # Load Balancer: 63 chars max
  lb_backend_service_name = substr("${local.safe_base_name}-backend", 0, 63)
  lb_url_map_name         = substr("${local.safe_base_name}-url-map", 0, 63)
  lb_target_proxy_name    = substr("${local.safe_base_name}-proxy", 0, 63)
  lb_forwarding_rule_name = substr("${local.safe_base_name}-fwd-rule", 0, 63)

  common_labels = {
    project     = var.project_name
    environment = var.environment
    application = var.app_name
    managed_by  = "terraform"
  }
}
