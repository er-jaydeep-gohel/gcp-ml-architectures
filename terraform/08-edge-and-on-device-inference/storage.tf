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

# TensorFlow Lite Models Bucket
resource "google_storage_bucket" "tflite" {
  name          = local.bucket_tflite_name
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
      num_newer_versions = 5
    }
    action {
      type = "Delete"
    }
  }

  labels = local.common_labels
}

# Edge Device Logs Bucket
resource "google_storage_bucket" "edge_logs" {
  name          = local.bucket_edge_logs_name
  location      = var.region
  project       = var.project_id
  force_destroy = false

  uniform_bucket_level_access = true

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
