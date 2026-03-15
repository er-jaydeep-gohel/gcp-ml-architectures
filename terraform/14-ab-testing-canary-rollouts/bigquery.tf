# BigQuery Dataset for Experiments
resource "google_bigquery_dataset" "experiments" {
  dataset_id  = local.bq_dataset_experiments_name
  location    = var.region
  project     = var.project_id
  description = "A/B testing and canary deployment metrics"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Predictions Table
resource "google_bigquery_table" "predictions" {
  dataset_id = google_bigquery_dataset.experiments.dataset_id
  table_id   = local.bq_table_predictions_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  clustering = ["model_version", "user_id"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Prediction timestamp"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version (e.g., v1.0, v2.0)"
    },
    {
      name        = "user_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "User identifier"
    },
    {
      name        = "prediction"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Model prediction"
    },
    {
      name        = "latency_ms"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Prediction latency in milliseconds"
    },
    {
      name        = "error"
      type        = "BOOLEAN"
      mode        = "REQUIRED"
      description = "Whether prediction resulted in error"
    }
  ])

  labels = local.common_labels
}

# Metrics Table
resource "google_bigquery_table" "metrics" {
  dataset_id = google_bigquery_dataset.experiments.dataset_id
  table_id   = local.bq_table_metrics_name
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
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "metric_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Metric name (e.g., error_rate, latency_p99, ctr)"
    },
    {
      name        = "metric_value"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Metric value"
    },
    {
      name        = "traffic_percent"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Traffic percentage for this model version"
    }
  ])

  labels = local.common_labels
}

# A/B Test Results Table
resource "google_bigquery_table" "ab_results" {
  dataset_id = google_bigquery_dataset.experiments.dataset_id
  table_id   = local.bq_table_ab_results_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "test_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "A/B test identifier"
    },
    {
      name        = "start_time"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Test start time"
    },
    {
      name        = "end_time"
      type        = "TIMESTAMP"
      mode        = "NULLABLE"
      description = "Test end time"
    },
    {
      name        = "control_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Control model version"
    },
    {
      name        = "treatment_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Treatment model version"
    },
    {
      name        = "metric_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Primary metric (e.g., CTR, revenue)"
    },
    {
      name        = "control_mean"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Control group mean"
    },
    {
      name        = "treatment_mean"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Treatment group mean"
    },
    {
      name        = "p_value"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Statistical significance (p-value)"
    },
    {
      name        = "effect_size"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Relative improvement (%)"
    },
    {
      name        = "decision"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Decision (rollout, rollback, continue)"
    }
  ])

  labels = local.common_labels
}
