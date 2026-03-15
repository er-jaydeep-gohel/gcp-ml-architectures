# Data source for project
data "google_project" "project" {
  project_id = var.project_id
}

# KMS Keyring
resource "google_kms_key_ring" "keyring" {
  count    = var.enable_cmek ? 1 : 0
  name     = local.kms_keyring_name
  location = var.region
  project  = var.project_id
}

# KMS Crypto Key
resource "google_kms_crypto_key" "key" {
  count           = var.enable_cmek ? 1 : 0
  name            = local.kms_key_name
  key_ring        = google_kms_key_ring.keyring[0].id
  rotation_period = "7776000s" # 90 days

  lifecycle {
    prevent_destroy = true
  }

  labels = local.common_labels
}

# Grant GCS service account access to KMS key
resource "google_kms_crypto_key_iam_member" "gcs_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gs-project-accounts.iam.gserviceaccount.com"
}

# Grant BigQuery service account access to KMS key
resource "google_kms_crypto_key_iam_member" "bigquery_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:bq-${data.google_project.project.number}@bigquery-encryption.iam.gserviceaccount.com"
}

# Training Data Bucket with Lifecycle Policies
resource "google_storage_bucket" "training_data" {
  name          = local.bucket_training_data_name
  location      = var.region
  project       = var.project_id
  force_destroy = false

  uniform_bucket_level_access = true

  # Cost Optimization: Lifecycle policies
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  encryption {
    default_kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Models Bucket
resource "google_storage_bucket" "models" {
  name          = local.bucket_models_name
  location      = var.region
  project       = var.project_id
  force_destroy = false

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Checkpoints Bucket
resource "google_storage_bucket" "checkpoints" {
  name          = local.bucket_checkpoints_name
  location      = var.region
  project       = var.project_id
  force_destroy = false

  uniform_bucket_level_access = true

  # Cost Optimization: Delete old checkpoints
  lifecycle_rule {
    condition {
      age = 7
    }
    action {
      type = "Delete"
    }
  }

  encryption {
    default_kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}
