# Input Data Bucket
resource "google_storage_bucket" "input" {
  name          = local.bucket_input_name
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

  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type = "Delete"
    }
  }

  labels = local.common_labels
}

# Output Results Bucket
resource "google_storage_bucket" "output" {
  name          = local.bucket_output_name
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

  lifecycle_rule {
    condition {
      age = 365
    }
    action {
      type = "Delete"
    }
  }

  labels = local.common_labels
}

# Error Files Bucket
resource "google_storage_bucket" "errors" {
  name          = local.bucket_errors_name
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

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  labels = local.common_labels
}

# Model Artifacts Bucket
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

# Cloud Functions Source Code Bucket
resource "google_storage_bucket" "functions" {
  name          = local.function_bucket_name
  location      = var.region
  project       = var.project_id
  force_destroy = true

  uniform_bucket_level_access = true

  labels = local.common_labels
}
