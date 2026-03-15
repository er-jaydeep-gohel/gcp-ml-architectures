# BigQuery Dataset for Graph Data
resource "google_bigquery_dataset" "graph" {
  dataset_id  = local.bq_dataset_graph_name
  location    = var.region
  project     = var.project_id
  description = "Graph data (nodes, edges, embeddings, predictions)"

  default_encryption_configuration {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Nodes Table
resource "google_bigquery_table" "nodes" {
  dataset_id = google_bigquery_dataset.graph.dataset_id
  table_id   = local.bq_table_nodes_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "user_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "User ID (node identifier)"
    },
    {
      name        = "age"
      type        = "INTEGER"
      mode        = "NULLABLE"
      description = "User age"
    },
    {
      name        = "location"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "User location"
    },
    {
      name        = "interests"
      type        = "STRING"
      mode        = "REPEATED"
      description = "User interests"
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Node creation timestamp"
    }
  ])

  labels = local.common_labels
}

# Edges Table
resource "google_bigquery_table" "edges" {
  dataset_id = google_bigquery_dataset.graph.dataset_id
  table_id   = local.bq_table_edges_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "user_id_1"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Source node ID"
    },
    {
      name        = "user_id_2"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "Destination node ID"
    },
    {
      name        = "friendship_date"
      type        = "DATE"
      mode        = "NULLABLE"
      description = "Edge creation date"
    },
    {
      name        = "weight"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Edge weight"
    }
  ])

  labels = local.common_labels
}

# Embeddings Table
resource "google_bigquery_table" "embeddings" {
  dataset_id = google_bigquery_dataset.graph.dataset_id
  table_id   = local.bq_table_embeddings_name
  project    = var.project_id

  schema = jsonencode([
    {
      name        = "user_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "User ID"
    },
    {
      name        = "embedding"
      type        = "FLOAT"
      mode        = "REPEATED"
      description = "Node embedding vector"
    },
    {
      name        = "model_version"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "GNN model version"
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Embedding creation timestamp"
    }
  ])

  labels = local.common_labels
}

# Predictions Table
resource "google_bigquery_table" "predictions" {
  dataset_id = google_bigquery_dataset.graph.dataset_id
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
      name        = "user_id"
      type        = "INTEGER"
      mode        = "REQUIRED"
      description = "User ID"
    },
    {
      name        = "prediction_type"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Prediction type (node_classification, link_prediction)"
    },
    {
      name        = "predicted_interests"
      type        = "STRING"
      mode        = "REPEATED"
      description = "Predicted user interests"
    },
    {
      name        = "recommended_friends"
      type        = "INTEGER"
      mode        = "REPEATED"
      description = "Recommended friend IDs"
    },
    {
      name        = "confidence"
      type        = "FLOAT"
      mode        = "NULLABLE"
      description = "Prediction confidence"
    }
  ])

  labels = local.common_labels
}
