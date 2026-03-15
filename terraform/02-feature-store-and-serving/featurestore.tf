# Vertex AI Feature Store
resource "google_vertex_ai_featurestore" "main" {
  provider = google-beta

  name    = local.featurestore_name
  region  = var.region
  project = var.project_id

  online_serving_config {
    fixed_node_count = var.online_store_enable_autoscaling ? null : var.online_store_node_count

    dynamic "scaling" {
      for_each = var.online_store_enable_autoscaling ? [1] : []
      content {
        min_node_count = var.online_store_min_nodes
        max_node_count = var.online_store_max_nodes
        # cpu_utilization_target = var.online_store_cpu_utilization_target
      }
    }
  }

  dynamic "encryption_spec" {
    for_each = var.enable_cmek ? [1] : []
    content {
      kms_key_name = google_kms_crypto_key.key[0].id
    }
  }

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}

# User Entity Type
resource "google_vertex_ai_featurestore_entitytype" "user" {
  provider = google-beta

  name         = local.entity_user_name
  featurestore = google_vertex_ai_featurestore.main.id

  monitoring_config {
    snapshot_analysis {
      disabled                 = false
      monitoring_interval_days = 1
    }
  }

  labels = local.common_labels
}

# User Features
resource "google_vertex_ai_featurestore_entitytype_feature" "user_avg_session_duration" {
  provider = google-beta

  name       = "avg_session_duration"
  entitytype = google_vertex_ai_featurestore_entitytype.user.id

  value_type = "DOUBLE"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "user_total_purchases" {
  provider = google-beta

  name       = "total_purchases"
  entitytype = google_vertex_ai_featurestore_entitytype.user.id

  value_type = "INT64"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "user_avg_purchase_amount" {
  provider = google-beta

  name       = "avg_purchase_amount"
  entitytype = google_vertex_ai_featurestore_entitytype.user.id

  value_type = "DOUBLE"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "user_days_since_last_login" {
  provider = google-beta

  name       = "days_since_last_login"
  entitytype = google_vertex_ai_featurestore_entitytype.user.id

  value_type = "INT64"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "user_segment" {
  provider = google-beta

  name       = "user_segment"
  entitytype = google_vertex_ai_featurestore_entitytype.user.id

  value_type = "STRING"

  labels = local.common_labels
}

# Product Entity Type
resource "google_vertex_ai_featurestore_entitytype" "product" {
  provider = google-beta

  name         = local.entity_product_name
  featurestore = google_vertex_ai_featurestore.main.id

  monitoring_config {
    snapshot_analysis {
      disabled                 = false
      monitoring_interval_days = 1
    }
  }

  labels = local.common_labels
}

# Product Features
resource "google_vertex_ai_featurestore_entitytype_feature" "product_total_views_7d" {
  provider = google-beta

  name       = "total_views_7d"
  entitytype = google_vertex_ai_featurestore_entitytype.product.id

  value_type = "INT64"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "product_total_purchases_7d" {
  provider = google-beta

  name       = "total_purchases_7d"
  entitytype = google_vertex_ai_featurestore_entitytype.product.id

  value_type = "INT64"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "product_avg_rating" {
  provider = google-beta

  name       = "avg_rating"
  entitytype = google_vertex_ai_featurestore_entitytype.product.id

  value_type = "DOUBLE"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "product_stock_level" {
  provider = google-beta

  name       = "stock_level"
  entitytype = google_vertex_ai_featurestore_entitytype.product.id

  value_type = "INT64"

  labels = local.common_labels
}

resource "google_vertex_ai_featurestore_entitytype_feature" "product_category" {
  provider = google-beta

  name       = "category"
  entitytype = google_vertex_ai_featurestore_entitytype.product.id

  value_type = "STRING"

  labels = local.common_labels
}
