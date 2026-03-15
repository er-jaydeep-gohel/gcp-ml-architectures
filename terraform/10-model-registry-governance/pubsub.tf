# Model Events Topic
resource "google_pubsub_topic" "model_events" {
  name    = local.pubsub_model_events_topic_name
  project = var.project_id

  message_retention_duration = "604800s" # 7 days

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Approval Topic
resource "google_pubsub_topic" "approval" {
  name    = local.pubsub_approval_topic_name
  project = var.project_id

  message_retention_duration = "86400s" # 1 day

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Model Events Subscription
resource "google_pubsub_subscription" "model_events" {
  name    = "${local.pubsub_model_events_topic_name}-sub"
  topic   = google_pubsub_topic.model_events.name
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

# Approval Subscription
resource "google_pubsub_subscription" "approval" {
  name    = "${local.pubsub_approval_topic_name}-sub"
  topic   = google_pubsub_topic.approval.name
  project = var.project_id

  ack_deadline_seconds = 300

  expiration_policy {
    ttl = "" # Never expire
  }

  labels = local.common_labels
}
