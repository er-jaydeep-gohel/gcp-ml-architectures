# Pub/Sub Topic for Batch Events
resource "google_pubsub_topic" "batch_events" {
  name    = local.pubsub_topic_name
  project = var.project_id

  message_retention_duration = "86400s" # 1 day

  labels = local.common_labels
}

# Pub/Sub Topic for Error Notifications
resource "google_pubsub_topic" "batch_errors" {
  count   = var.enable_error_notifications ? 1 : 0
  name    = local.pubsub_errors_topic_name
  project = var.project_id

  message_retention_duration = "604800s" # 7 days

  labels = local.common_labels
}

# Pub/Sub Subscription for Batch Events
resource "google_pubsub_subscription" "batch_events_sub" {
  name    = "${local.pubsub_topic_name}-sub"
  topic   = google_pubsub_topic.batch_events.name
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

# Pub/Sub Subscription for Error Notifications
resource "google_pubsub_subscription" "batch_errors_sub" {
  count   = var.enable_error_notifications ? 1 : 0
  name    = "${local.pubsub_errors_topic_name}-sub"
  topic   = google_pubsub_topic.batch_errors[0].name
  project = var.project_id

  ack_deadline_seconds = 300

  expiration_policy {
    ttl = "" # Never expire
  }

  labels = local.common_labels
}
