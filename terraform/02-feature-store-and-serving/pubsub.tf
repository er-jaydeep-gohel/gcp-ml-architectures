# Pub/Sub Topic for Events
resource "google_pubsub_topic" "events" {
  name    = local.pubsub_topic_events_name
  project = var.project_id

  message_retention_duration = "86400s" # 1 day

  dynamic "message_storage_policy" {
    for_each = var.region != null ? [1] : []
    content {
      allowed_persistence_regions = [var.region]
    }
  }

  labels = local.common_labels

  depends_on = [
    google_project_service.required_apis,
    google_kms_crypto_key_iam_member.pubsub_kms
  ]
}

# Pub/Sub Subscription for Dataflow
resource "google_pubsub_subscription" "events" {
  name    = local.pubsub_subscription_name
  topic   = google_pubsub_topic.events.name
  project = var.project_id

  ack_deadline_seconds = 600

  expiration_policy {
    ttl = "" # Never expire
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  labels = local.common_labels
}
