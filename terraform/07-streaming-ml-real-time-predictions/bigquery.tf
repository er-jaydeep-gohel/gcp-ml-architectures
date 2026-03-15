# BigQuery Dataset for Predictions
resource "google_bigquery_dataset" "predictions" {
  dataset_id  = local.bq_dataset_predictions_name
  location    = var.region
  project     = var.project_id
  description = "Streaming predictions dataset"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  default_table_expiration_ms = 31536000000 # 365 days

  labels = local.common_labels
}

# Predictions Table
resource "google_bigquery_table" "predictions" {
  dataset_id = google_bigquery_dataset.predictions.dataset_id
  table_id   = local.bq_table_predictions_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "prediction_timestamp"
  }

  clustering = ["event_id"]

  schema = jsonencode([
    {
      name        = "event_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique event identifier"
    },
    {
      name        = "user_id"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "User identifier"
    },
    {
      name        = "event_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Type of event"
    },
    {
      name        = "event_data"
      type        = "JSON"
      mode        = "NULLABLE"
      description = "Event payload"
    },
    {
      name        = "prediction"
      type        = "FLOAT64"
      mode        = "REQUIRED"
      description = "Model prediction score"
    },
    {
      name        = "prediction_timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "When prediction was made"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version used"
    },
    {
      name        = "processing_time_ms"
      type        = "INT64"
      mode        = "NULLABLE"
      description = "Processing time in milliseconds"
    }
  ])

  labels = local.common_labels
}

# Dead Letter Queue Table
resource "google_bigquery_table" "dlq" {
  dataset_id = google_bigquery_dataset.predictions.dataset_id
  table_id   = local.bq_table_dlq_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "error_timestamp"
  }

  schema = jsonencode([
    {
      name        = "message_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Pub/Sub message ID"
    },
    {
      name        = "message_data"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Original message data"
    },
    {
      name        = "error_message"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Error description"
    },
    {
      name        = "error_timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "When error occurred"
    },
    {
      name        = "stack_trace"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Error stack trace"
    }
  ])

  labels = local.common_labels
}
