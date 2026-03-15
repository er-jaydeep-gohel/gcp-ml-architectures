# BigQuery Dataset for Training Data
resource "google_bigquery_dataset" "training" {
  dataset_id  = local.bq_dataset_training_name
  location    = var.region
  project     = var.project_id
  description = "Training data and experiment tracking"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Customer Churn Table (Sample Training Data)
resource "google_bigquery_table" "customer_churn" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_customer_churn_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "customer_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Customer identifier"
    },
    {
      name        = "age"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Customer age"
    },
    {
      name        = "tenure"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Months as customer"
    },
    {
      name        = "monthly_charges"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Monthly charges"
    },
    {
      name        = "total_charges"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Total charges"
    },
    {
      name        = "churn"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Churn label (0=No, 1=Yes)"
    }
  ])

  labels = local.common_labels
}

# Experiment Runs Table
resource "google_bigquery_table" "experiment_runs" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_experiment_runs_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "run_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Experiment run identifier"
    },
    {
      name        = "experiment_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Experiment name"
    },
    {
      name        = "model_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model type (AutoML, XGBoost, etc.)"
    },
    {
      name        = "hyperparameters"
      type        = "JSON"
      mode        = "NULLABLE"
      description = "Hyperparameters JSON"
    },
    {
      name        = "start_time"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Training start time"
    },
    {
      name        = "end_time"
      type        = "TIMESTAMP"
      mode        = "NULLABLE"
      description = "Training end time"
    },
    {
      name        = "model_uri"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "GCS URI of trained model"
    }
  ])

  labels = local.common_labels
}

# Model Metrics Table
resource "google_bigquery_table" "model_metrics" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  table_id   = local.bq_table_model_metrics_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "run_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Experiment run identifier"
    },
    {
      name        = "metric_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Metric name (AUC, Precision, Recall, F1)"
    },
    {
      name        = "metric_value"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Metric value"
    },
    {
      name        = "dataset_split"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Dataset split (train, validation, test)"
    }
  ])

  labels = local.common_labels
}
