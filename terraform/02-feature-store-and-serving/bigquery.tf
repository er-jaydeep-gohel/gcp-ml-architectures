# Features Dataset
resource "google_bigquery_dataset" "features" {
  dataset_id  = local.bq_dataset_features_name
  location    = var.region
  project     = var.project_id
  description = "Feature data for offline store"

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

# User Features Table
resource "google_bigquery_table" "user_features" {
  dataset_id = google_bigquery_dataset.features.dataset_id
  table_id   = local.bq_table_user_features_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "feature_timestamp"
  }

  clustering = ["entity_id"]

  schema = jsonencode([
    {
      name = "entity_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "feature_timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "avg_session_duration"
      type = "FLOAT64"
      mode = "NULLABLE"
    },
    {
      name = "total_purchases"
      type = "INTEGER"
      mode = "NULLABLE"
    },
    {
      name = "avg_purchase_amount"
      type = "NUMERIC"
      mode = "NULLABLE"
    },
    {
      name = "days_since_last_login"
      type = "INTEGER"
      mode = "NULLABLE"
    },
    {
      name = "user_segment"
      type = "STRING"
      mode = "NULLABLE"
    }
  ])

  labels = local.common_labels
}

# Product Features Table
resource "google_bigquery_table" "product_features" {
  dataset_id = google_bigquery_dataset.features.dataset_id
  table_id   = local.bq_table_product_features_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "feature_timestamp"
  }

  clustering = ["entity_id"]

  schema = jsonencode([
    {
      name = "entity_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "feature_timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "total_views_7d"
      type = "INTEGER"
      mode = "NULLABLE"
    },
    {
      name = "total_purchases_7d"
      type = "INTEGER"
      mode = "NULLABLE"
    },
    {
      name = "avg_rating"
      type = "FLOAT64"
      mode = "NULLABLE"
    },
    {
      name = "stock_level"
      type = "INTEGER"
      mode = "NULLABLE"
    },
    {
      name = "category"
      type = "STRING"
      mode = "NULLABLE"
    }
  ])

  labels = local.common_labels
}
