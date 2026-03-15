# Predictions Dataset
resource "google_bigquery_dataset" "predictions" {
  count = var.enable_request_logging ? 1 : 0

  dataset_id  = local.bq_dataset_predictions_name
  location    = var.region
  project     = var.project_id
  description = "Prediction request/response logs"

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

# Payload Logs Table
resource "google_bigquery_table" "payload_logs" {
  count = var.enable_request_logging ? 1 : 0

  dataset_id = google_bigquery_dataset.predictions[0].dataset_id
  table_id   = local.bq_table_payload_logs_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }

  clustering = ["endpoint_id", "model_version"]

  schema = jsonencode([
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "endpoint_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "model_version"
      type = "STRING"
      mode = "NULLABLE"
    },
    {
      name = "request_payload"
      type = "JSON"
      mode = "NULLABLE"
    },
    {
      name = "response_payload"
      type = "JSON"
      mode = "NULLABLE"
    },
    {
      name = "latency_ms"
      type = "FLOAT64"
      mode = "NULLABLE"
    },
    {
      name = "status_code"
      type = "INTEGER"
      mode = "NULLABLE"
    }
  ])

  labels = local.common_labels
}
