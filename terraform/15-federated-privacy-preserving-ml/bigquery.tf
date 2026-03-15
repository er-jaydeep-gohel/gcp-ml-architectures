# BigQuery Dataset for Federated Learning
resource "google_bigquery_dataset" "federated" {
  dataset_id  = local.bq_dataset_federated_name
  location    = var.region
  project     = var.project_id
  description = "Federated learning training metrics and device participation"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Training Rounds Table
resource "google_bigquery_table" "training_rounds" {
  dataset_id = google_bigquery_dataset.federated.dataset_id
  table_id   = local.bq_table_training_rounds_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "round_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Training round number"
    },
    {
      name        = "start_time"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Round start time"
    },
    {
      name        = "end_time"
      type        = "TIMESTAMP"
      mode        = "NULLABLE"
      description = "Round end time"
    },
    {
      name        = "devices_selected"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Number of devices selected"
    },
    {
      name        = "devices_completed"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Number of devices that completed training"
    },
    {
      name        = "global_loss"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Global model loss"
    },
    {
      name        = "global_accuracy"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Global model accuracy"
    },
    {
      name        = "privacy_epsilon"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Differential privacy epsilon used"
    }
  ])

  labels = local.common_labels
}

# Device Metrics Table
resource "google_bigquery_table" "device_metrics" {
  dataset_id = google_bigquery_dataset.federated.dataset_id
  table_id   = local.bq_table_device_metrics_name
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
      name        = "round_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Training round number"
    },
    {
      name        = "device_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Device identifier (hashed)"
    },
    {
      name        = "local_loss"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Local model loss"
    },
    {
      name        = "local_accuracy"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Local model accuracy"
    },
    {
      name        = "training_time_seconds"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Training time on device"
    },
    {
      name        = "num_samples"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Number of local samples"
    }
  ])

  labels = local.common_labels
}

# Model Updates Table
resource "google_bigquery_table" "model_updates" {
  dataset_id = google_bigquery_dataset.federated.dataset_id
  table_id   = local.bq_table_model_updates_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "round_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Training round number"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version identifier"
    },
    {
      name        = "model_uri"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "GCS URI of global model"
    },
    {
      name        = "aggregation_method"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Aggregation method (e.g., FedAvg, FedProx)"
    },
    {
      name        = "noise_multiplier"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Differential privacy noise multiplier"
    }
  ])

  labels = local.common_labels
}
