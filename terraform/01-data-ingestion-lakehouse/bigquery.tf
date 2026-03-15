# Raw Dataset
resource "google_bigquery_dataset" "raw" {
  dataset_id  = local.bq_dataset_raw_name
  location    = var.region
  project     = var.project_id
  description = "Raw data landing zone"

  default_partition_expiration_ms = var.bq_partition_expiration_days * 24 * 60 * 60 * 1000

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

# Curated Dataset
resource "google_bigquery_dataset" "curated" {
  dataset_id  = local.bq_dataset_curated_name
  location    = var.region
  project     = var.project_id
  description = "Curated data for ML and analytics"

  default_partition_expiration_ms = var.bq_partition_expiration_days * 24 * 60 * 60 * 1000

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

# Events Table (Streaming)
resource "google_bigquery_table" "events" {
  dataset_id = google_bigquery_dataset.curated.dataset_id
  table_id   = local.bq_table_events_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "event_timestamp"
  }

  clustering = ["user_id", "event_type"]

  schema = jsonencode([
    {
      name = "event_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "event_timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "user_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "event_type"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "properties"
      type = "JSON"
      mode = "NULLABLE"
    }
  ])

  labels = local.common_labels
}

# Transactions Table (Batch)
resource "google_bigquery_table" "transactions" {
  dataset_id = google_bigquery_dataset.curated.dataset_id
  table_id   = local.bq_table_transactions_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "transaction_date"
  }

  clustering = ["customer_id", "product_id"]

  schema = jsonencode([
    {
      name = "transaction_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "transaction_date"
      type = "DATE"
      mode = "REQUIRED"
    },
    {
      name = "customer_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "product_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "amount"
      type = "NUMERIC"
      mode = "REQUIRED"
    },
    {
      name = "quantity"
      type = "INTEGER"
      mode = "REQUIRED"
    }
  ])

  labels = local.common_labels
}
