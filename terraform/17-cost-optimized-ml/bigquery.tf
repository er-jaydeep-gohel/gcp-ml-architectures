# BigQuery Dataset for Training Metrics
resource "google_bigquery_dataset" "training" {
  dataset_id  = local.bq_dataset_training_name
  location    = var.region
  project     = var.project_id
  description = "Training metrics and cost tracking"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Training Metrics Table (Partitioned for Cost Optimization)
resource "google_bigquery_table" "training_metrics" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_metrics_name
  project    = var.project_id

  # Cost Optimization: Partition by date
  time_partitioning {
    type = "DAY"
  }

  # Cost Optimization: Cluster by frequently queried columns
  clustering = ["model_name", "experiment_id"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Metric timestamp"
    },
    {
      name        = "model_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model name"
    },
    {
      name        = "experiment_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Experiment identifier"
    },
    {
      name        = "epoch"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Training epoch"
    },
    {
      name        = "train_loss"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Training loss"
    },
    {
      name        = "val_loss"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Validation loss"
    },
    {
      name        = "train_accuracy"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Training accuracy"
    },
    {
      name        = "val_accuracy"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Validation accuracy"
    },
    {
      name        = "vm_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "VM type (spot or on-demand)"
    }
  ])

  labels = local.common_labels
}

# Resource Costs Table (Partitioned for Cost Optimization)
resource "google_bigquery_table" "resource_costs" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_costs_name
  project    = var.project_id

  # Cost Optimization: Partition by date
  time_partitioning {
    type = "DAY"
  }

  # Cost Optimization: Cluster by resource type and team
  clustering = ["resource_type", "team"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Cost timestamp"
    },
    {
      name        = "resource_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Resource type (training, serving, storage)"
    },
    {
      name        = "resource_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Resource name"
    },
    {
      name        = "team"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Team name"
    },
    {
      name        = "model_name"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Model name"
    },
    {
      name        = "cost_usd"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Cost in USD"
    },
    {
      name        = "vm_type"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "VM type (spot or on-demand)"
    }
  ])

  labels = local.common_labels
}
