# Telemetry Topic for Device Metrics
resource "google_pubsub_topic" "telemetry" {
  name    = local.pubsub_telemetry_topic_name
  project = var.project_id

  message_retention_duration = "604800s" # 7 days

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Commands Topic for Device Control
resource "google_pubsub_topic" "commands" {
  name    = local.pubsub_commands_topic_name
  project = var.project_id

  message_retention_duration = "86400s" # 1 day

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Telemetry Subscription
resource "google_pubsub_subscription" "telemetry" {
  name    = "${local.pubsub_telemetry_topic_name}-sub"
  topic   = google_pubsub_topic.telemetry.name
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

# Commands Subscription
resource "google_pubsub_subscription" "commands" {
  name    = "${local.pubsub_commands_topic_name}-sub"
  topic   = google_pubsub_topic.commands.name
  project = var.project_id

  ack_deadline_seconds = 300

  expiration_policy {
    ttl = "" # Never expire
  }

  labels = local.common_labels
}
