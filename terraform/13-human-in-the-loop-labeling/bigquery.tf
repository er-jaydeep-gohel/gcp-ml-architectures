# BigQuery Dataset for Labeling
resource "google_bigquery_dataset" "labeling" {
  dataset_id  = local.bq_dataset_labeling_name
  location    = var.region
  project     = var.project_id
  description = "Data labeling results and quality metrics"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Labels Table
resource "google_bigquery_table" "labels" {
  dataset_id = google_bigquery_dataset.labeling.dataset_id
  table_id   = local.bq_table_labels_name
  project    = var.project_id

  time_partitioning {
    type = "DAY"
  }

  clustering = ["job_id", "label"]

  schema = jsonencode([
    {
      name        = "timestamp"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Label timestamp"
    },
    {
      name        = "job_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Labeling job ID"
    },
    {
      name        = "item_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Item identifier (e.g., image URI)"
    },
    {
      name        = "label"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Assigned label"
    },
    {
      name        = "confidence"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Label confidence (0-1)"
    },
    {
      name        = "labeler_count"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Number of labelers who labeled this item"
    },
    {
      name        = "agreement"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Inter-annotator agreement (0-1)"
    },
    {
      name        = "labeler_ids"
      type        = "STRING"
      mode        = "REPEATED"
      description = "List of labeler IDs"
    },
    {
      name        = "is_prelabeled"
      type        = "BOOLEAN"
      mode        = "REQUIRED"
      description = "Whether item was pre-labeled by model"
    }
  ])

  labels = local.common_labels
}

# Quality Metrics Table
resource "google_bigquery_table" "quality_metrics" {
  dataset_id = google_bigquery_dataset.labeling.dataset_id
  table_id   = local.bq_table_quality_metrics_name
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
      name        = "job_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Labeling job ID"
    },
    {
      name        = "inter_annotator_agreement"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Overall inter-annotator agreement"
    },
    {
      name        = "labels_per_day"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Throughput (labels per day)"
    },
    {
      name        = "avg_confidence"
      type        = "FLOAT"
      mode        = "REQUIRED"
      description = "Average label confidence"
    },
    {
      name        = "low_confidence_count"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Number of low confidence labels"
    }
  ])

  labels = local.common_labels
}

# Labeler Stats Table
resource "google_bigquery_table" "labeler_stats" {
  dataset_id = google_bigquery_dataset.labeling.dataset_id
  table_id   = local.bq_table_labeler_stats_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "labeler_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Labeler identifier"
    },
    {
      name        = "total_labels"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Total labels provided"
    },
    {
      name        = "accuracy"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Accuracy vs gold standard"
    },
    {
      name        = "avg_time_per_label"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Average time per label (seconds)"
    },
    {
      name        = "last_active"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Last activity timestamp"
    }
  ])

  labels = local.common_labels
}
