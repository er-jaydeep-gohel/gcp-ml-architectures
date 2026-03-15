# BigQuery Dataset for Input Data
resource "google_bigquery_dataset" "input" {
  dataset_id  = local.bq_dataset_input_name
  location    = var.region
  project     = var.project_id
  description = "Input dataset for batch inference"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# BigQuery Dataset for Output Predictions
resource "google_bigquery_dataset" "output" {
  dataset_id  = local.bq_dataset_output_name
  location    = var.region
  project     = var.project_id
  description = "Output dataset for batch predictions"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  default_table_expiration_ms = 31536000000 # 365 days

  labels = local.common_labels
}

# Input Table Schema
resource "google_bigquery_table" "input" {
  dataset_id = google_bigquery_dataset.input.dataset_id
  table_id   = local.bq_table_input_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "created_at"
  }

  clustering = ["user_id"]

  schema = jsonencode([
    {
      name        = "user_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique user identifier"
    },
    {
      name        = "transaction_amount"
      type        = "FLOAT64"
      mode        = "REQUIRED"
      description = "Transaction amount"
    },
    {
      name        = "merchant_category"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Merchant category code"
    },
    {
      name        = "transaction_time"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Transaction timestamp"
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Record creation timestamp"
    }
  ])

  labels = local.common_labels
}

# Output Table Schema
resource "google_bigquery_table" "output" {
  dataset_id = google_bigquery_dataset.output.dataset_id
  table_id   = local.bq_table_output_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "prediction_timestamp"
  }

  clustering = ["user_id"]

  schema = jsonencode([
    {
      name        = "user_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique user identifier"
    },
    {
      name        = "fraud_probability"
      type        = "FLOAT64"
      mode        = "REQUIRED"
      description = "Predicted fraud probability"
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
      description = "Model version used for prediction"
    },
    {
      name        = "job_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Batch job ID"
    }
  ])

  labels = local.common_labels
}
