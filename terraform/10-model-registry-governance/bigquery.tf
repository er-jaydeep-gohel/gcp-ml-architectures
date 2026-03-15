# BigQuery Dataset for Model Registry
resource "google_bigquery_dataset" "registry" {
  dataset_id  = local.bq_dataset_registry_name
  location    = var.region
  project     = var.project_id
  description = "Model registry metadata and lineage"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Models Table
resource "google_bigquery_table" "models" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  table_id   = local.bq_table_models_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique model identifier"
    },
    {
      name        = "model_name"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model name"
    },
    {
      name        = "framework"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "ML framework (TensorFlow, PyTorch, etc.)"
    },
    {
      name        = "owner"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model owner email"
    },
    {
      name        = "domain"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Business domain"
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Creation timestamp"
    },
    {
      name        = "labels"
      type        = "JSON"
      mode        = "NULLABLE"
      description = "Model labels"
    }
  ])

  labels = local.common_labels
}

# Model Versions Table
resource "google_bigquery_table" "model_versions" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  table_id   = local.bq_table_versions_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "registered_at"
  }

  clustering = ["model_id", "version", "status"]

  schema = jsonencode([
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version (semantic versioning)"
    },
    {
      name        = "status"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Status (CANDIDATE, STAGING, PRODUCTION, ARCHIVED)"
    },
    {
      name        = "artifact_uri"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "GCS URI to model artifacts"
    },
    {
      name        = "metrics"
      type        = "JSON"
      mode        = "NULLABLE"
      description = "Model metrics (accuracy, AUC, etc.)"
    },
    {
      name        = "hyperparameters"
      type        = "JSON"
      mode        = "NULLABLE"
      description = "Training hyperparameters"
    },
    {
      name        = "training_dataset"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Training dataset URI"
    },
    {
      name        = "git_commit"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Git commit hash"
    },
    {
      name        = "registered_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Registration timestamp"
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

# Deployments Table
resource "google_bigquery_table" "deployments" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  table_id   = local.bq_table_deployments_name
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "deployed_at"
  }

  clustering = ["model_id", "version", "environment"]

  schema = jsonencode([
    {
      name        = "deployment_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique deployment identifier"
    },
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "environment"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Deployment environment (staging, production)"
    },
    {
      name        = "endpoint_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Vertex AI endpoint ID"
    },
    {
      name        = "traffic_percentage"
      type        = "INT64"
      mode        = "REQUIRED"
      description = "Traffic percentage (0-100)"
    },
    {
      name        = "deployed_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Deployment timestamp"
    },
    {
      name        = "deployed_by"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "User who deployed the model"
    },
    {
      name        = "approved_by"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "User who approved the deployment"
    }
  ])

  labels = local.common_labels
}

# Lineage Table
resource "google_bigquery_table" "lineage" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  table_id   = local.bq_table_lineage_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "model_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model identifier"
    },
    {
      name        = "version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Model version"
    },
    {
      name        = "training_job_id"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Vertex AI training job ID"
    },
    {
      name        = "dataset_uri"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Training dataset URI"
    },
    {
      name        = "code_uri"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Training code URI"
    },
    {
      name        = "parent_model_id"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Parent model ID (for fine-tuned models)"
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Lineage record creation timestamp"
    }
  ])

  labels = local.common_labels
}
