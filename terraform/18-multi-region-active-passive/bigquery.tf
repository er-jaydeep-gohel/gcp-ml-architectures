# BigQuery Dataset (Multi-Region US)
resource "google_bigquery_dataset" "training" {
  dataset_id  = local.bq_dataset_training_name
  location    = "US" # Multi-region (covers both us-central1 and us-east1)
  project     = var.project_id
  description = "Training data and predictions (multi-region)"

  # Multi-region dataset doesn't support CMEK with regional keys
  # Using default encryption for multi-region replication

  labels = local.common_labels
}

# Predictions Table
resource "google_bigquery_table" "predictions" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_predictions_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Prediction timestamp"
    },
    {
      name        = "region"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Serving region (primary or secondary)"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "prediction"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Prediction value"
    },
    {
      name        = "latency_ms"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Prediction latency in milliseconds"
    }
  ])

  labels = local.common_labels
}

# Failover Log Table
resource "google_bigquery_table" "failover_log" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_failover_log_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Failover event timestamp"
    },
    {
      name        = "event_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Event type (failover, failback, health_check_failure)"
    },
    {
      name        = "from_region"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Source region"
    },
    {
      name        = "to_region"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Target region"
    },
    {
      name        = "duration_seconds"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Failover duration in seconds"
    },
    {
      name        = "reason"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Failover reason"
    }
  ])

  labels = local.common_labels
}
