# BigQuery Dataset for Edge Logs
resource "google_bigquery_dataset" "edge_logs" {
  dataset_id  = local.bq_dataset_edge_logs_name
  location    = var.region
  project     = var.project_id
  description = "Edge device logs and telemetry"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  default_table_expiration_ms = 31536000000 # 365 days

  labels = local.common_labels
}

# Inference Logs Table
resource "google_bigquery_table" "inference_logs" {
  dataset_id = google_bigquery_dataset.edge_logs.dataset_id
  table_id   = local.bq_table_inference_logs_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "inference_timestamp"
  }

  clustering = ["device_id", "model_version"]

  schema = jsonencode([
    {
      name        = "device_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique device identifier"
    },
    {
      name        = "inference_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique inference identifier"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version used"
    },
    {
      name        = "input_type"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Type of input (image, sensor, etc.)"
    },
    {
      name        = "prediction"
      type        = "FLOAT64"
      mode        = "REQUIRED"
      description = "Prediction score"
    },
    {
      name        = "confidence"
      type        = "FLOAT64"
      mode        = "NULLABLE"
      description = "Prediction confidence"
    },
    {
      name        = "latency_ms"
      type        = "INT64"
      mode        = "REQUIRED"
      description = "Inference latency in milliseconds"
    },
    {
      name        = "inference_timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "When inference was performed"
    },
    {
      name        = "uploaded_timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "When log was uploaded to cloud"
    }
  ])

  labels = local.common_labels
}

# Device Metrics Table
resource "google_bigquery_table" "device_metrics" {
  dataset_id = google_bigquery_dataset.edge_logs.dataset_id
  table_id   = local.bq_table_device_metrics_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "metric_timestamp"
  }

  clustering = ["device_id"]

  schema = jsonencode([
    {
      name        = "device_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique device identifier"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Current model version"
    },
    {
      name        = "cpu_usage_percent"
      type        = "FLOAT64"
      mode        = "NULLABLE"
      description = "CPU usage percentage"
    },
    {
      name        = "memory_usage_mb"
      type        = "INT64"
      mode        = "NULLABLE"
      description = "Memory usage in MB"
    },
    {
      name        = "disk_usage_percent"
      type        = "FLOAT64"
      mode        = "NULLABLE"
      description = "Disk usage percentage"
    },
    {
      name        = "temperature_celsius"
      type        = "FLOAT64"
      mode        = "NULLABLE"
      description = "Device temperature"
    },
    {
      name        = "uptime_seconds"
      type        = "INT64"
      mode        = "NULLABLE"
      description = "Device uptime in seconds"
    },
    {
      name        = "metric_timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "When metric was collected"
    }
  ])

  labels = local.common_labels
}
