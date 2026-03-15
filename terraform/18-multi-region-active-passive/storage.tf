# Data source for project
data "google_project" "project" {
  project_id = var.project_id
}

# PRIMARY REGION KMS
resource "google_kms_key_ring" "keyring_primary" {
  count    = var.enable_cmek ? 1 : 0
  name     = local.kms_keyring_primary_name
  location = var.primary_region
  project  = var.project_id
}

resource "google_kms_crypto_key" "key_primary" {
  count           = var.enable_cmek ? 1 : 0
  name            = local.kms_key_primary_name
  key_ring        = google_kms_key_ring.keyring_primary[0].id
  rotation_period = "7776000s" # 90 days

  lifecycle {
    prevent_destroy = true
  }

  labels = local.common_labels
}

# SECONDARY REGION KMS
resource "google_kms_key_ring" "keyring_secondary" {
  count    = var.enable_cmek ? 1 : 0
  name     = local.kms_keyring_secondary_name
  location = var.secondary_region
  project  = var.project_id
}

resource "google_kms_crypto_key" "key_secondary" {
  count           = var.enable_cmek ? 1 : 0
  name            = local.kms_key_secondary_name
  key_ring        = google_kms_key_ring.keyring_secondary[0].id
  rotation_period = "7776000s" # 90 days

  lifecycle {
    prevent_destroy = true
  }

  labels = local.common_labels
}

# Grant GCS service account access to KMS keys
resource "google_kms_crypto_key_iam_member" "gcs_key_user_primary" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key_primary[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gs-project-accounts.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "gcs_key_user_secondary" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key_secondary[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gs-project-accounts.iam.gserviceaccount.com"
}

# Grant BigQuery service account access to KMS keys
resource "google_kms_crypto_key_iam_member" "bigquery_key_user_primary" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key_primary[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:bq-${data.google_project.project.number}@bigquery-encryption.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "bigquery_key_user_secondary" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key_secondary[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:bq-${data.google_project.project.number}@bigquery-encryption.iam.gserviceaccount.com"
}

# Multi-Region Models Bucket
resource "google_storage_bucket" "models" {
  name          = local.bucket_models_name
  location      = "US" # Multi-region (covers both us-central1 and us-east1)
  project       = var.project_id
  force_destroy = false

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }

  # Multi-region bucket doesn't support CMEK with regional keys
  # Using default encryption for multi-region replication

  labels = local.common_labels
}
