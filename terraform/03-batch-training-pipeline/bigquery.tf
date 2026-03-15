# Training Dataset
resource "google_bigquery_dataset" "training" {
  dataset_id  = local.bq_dataset_training_name
  location    = var.region
  project     = var.project_id
  description = "Training and test data for ML models"

  dynamic "default_encryption_configuration" {
    for_each = var.enable_cmek ? [1] : []
    content {
      kms_key_name = google_kms_crypto_key.key[0].id
    }
  }

  labels = local.common_labels

  depends_on = [
    google_project_service.required_apis,
    google_kms_crypto_key_iam_member.bq_kms
  ]
}

# Train Data Table
resource "google_bigquery_table" "train_data" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_train_data_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }

  clustering = ["label"]

  schema = jsonencode([
    {
      name = "id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "features"
      type = "JSON"
      mode = "REQUIRED"
    },
    {
      name = "label"
      type = "STRING"
      mode = "REQUIRED"
    }
  ])

  labels = local.common_labels
}

# Test Data Table
resource "google_bigquery_table" "test_data" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_test_data_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }

  clustering = ["label"]

  schema = jsonencode([
    {
      name = "id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "features"
      type = "JSON"
      mode = "REQUIRED"
    },
    {
      name = "label"
      type = "STRING"
      mode = "REQUIRED"
    }
  ])

  labels = local.common_labels
}
