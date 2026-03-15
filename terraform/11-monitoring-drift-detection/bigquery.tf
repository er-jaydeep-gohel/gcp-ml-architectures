# BigQuery Dataset for Monitoring
resource "google_bigquery_dataset" "monitoring" {
  dataset_id  = local.bq_dataset_monitoring_name
  location    = var.region
  project     = var.project_id
  description = "Model monitoring logs and metrics"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Predictions Table (Schema will be auto-populated by Vertex AI, but defining structure for reference)
resource "google_bigquery_table" "predictions" {
  dataset_id = google_bigquery_dataset.monitoring.dataset_id
  table_id   = local.bq_table_predictions_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  clustering = ["endpoint_id", "model_id"]

  # Schema is flexible as it depends on the model inputs/outputs
  # Vertex AI will stream logs here
  deletion_protection = false

  labels = local.common_labels
}

# Drift Metrics Table
resource "google_bigquery_table" "drift_metrics" {
  dataset_id = google_bigquery_dataset.monitoring.dataset_id
  table_id   = local.bq_table_drift_metrics_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Metric timestamp"
    },
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "feature_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Feature name"
    },
    {
      name        = "metric_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Metric name (e.g., jensen_shannon_divergence)"
    },
    {
      name        = "metric_value"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Metric value"
    },
    {
      name        = "threshold"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Alert threshold"
    },
    {
      name        = "is_drift"
      type        = "BOOLEAN"
      mode        = "REQUIRED"
      description = "Whether drift was detected"
    }
  ])

  labels = local.common_labels
}
