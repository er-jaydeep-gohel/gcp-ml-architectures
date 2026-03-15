# BigQuery Dataset for Fairness Metrics
resource "google_bigquery_dataset" "fairness" {
  dataset_id  = local.bq_dataset_fairness_name
  location    = var.region
  project     = var.project_id
  description = "Fairness metrics and explanations"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Fairness Metrics Table
resource "google_bigquery_table" "fairness_metrics" {
  dataset_id = google_bigquery_dataset.fairness.dataset_id
  table_id   = local.bq_table_metrics_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  clustering = ["model_id", "protected_attribute"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Metric computation timestamp"
    },
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "protected_attribute"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Protected attribute (e.g., gender, race, age)"
    },
    {
      name        = "group_value"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Group value (e.g., male, female)"
    },
    {
      name        = "accuracy"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Accuracy for this group"
    },
    {
      name        = "false_positive_rate"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "False positive rate"
    },
    {
      name        = "false_negative_rate"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "False negative rate"
    },
    {
      name        = "demographic_parity"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Demographic parity difference"
    },
    {
      name        = "equal_opportunity"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Equal opportunity difference"
    },
    {
      name        = "passes_threshold"
      type        = "BOOLEAN"
      mode        = "REQUIRED"
      description = "Whether fairness threshold is met"
    }
  ])

  labels = local.common_labels
}

# Explanations Table
resource "google_bigquery_table" "explanations" {
  dataset_id = google_bigquery_dataset.fairness.dataset_id
  table_id   = local.bq_table_explanations_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  clustering = ["model_id", "endpoint_id"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Explanation timestamp"
    },
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "endpoint_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Endpoint identifier"
    },
    {
      name        = "instance_id"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Instance identifier"
    },
    {
      name        = "prediction"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Model prediction"
    },
    {
      name        = "feature_attributions"
      type        = "JSON"
      mode        = "REQUIRED"
      description = "Feature attributions (SHAP values)"
    },
    {
      name        = "approximation_error"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Explanation approximation error"
    }
  ])

  labels = local.common_labels
}

# Model Metadata Table
resource "google_bigquery_table" "model_metadata" {
  dataset_id = google_bigquery_dataset.fairness.dataset_id
  table_id   = local.bq_table_model_metadata_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "explanation_method"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Explanation method used"
    },
    {
      name        = "fairness_threshold"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Fairness threshold configured"
    },
    {
      name        = "protected_attributes"
      type        = "STRING"
      mode        = "REPEATED"
      description = "List of protected attributes"
    },
    {
      name        = "registered_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Model registration timestamp"
    },
    {
      name        = "registered_by"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "User who registered the model"
    }
  ])

  labels = local.common_labels
}
