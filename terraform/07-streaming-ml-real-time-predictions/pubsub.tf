# Input Topic for Event Stream
resource "google_pubsub_topic" "input" {
  name    = local.pubsub_input_topic_name
  project = var.project_id

  message_retention_duration = "${var.pubsub_message_retention_days * 24 * 3600}s"

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Output Topic for Predictions
resource "google_pubsub_topic" "output" {
  name    = local.pubsub_output_topic_name
  project = var.project_id

  message_retention_duration = "${var.pubsub_message_retention_days * 24 * 3600}s"

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Dead Letter Queue Topic
resource "google_pubsub_topic" "dlq" {
  name    = local.pubsub_dlq_topic_name
  project = var.project_id

  message_retention_duration = "${var.pubsub_message_retention_days * 24 * 3600}s"

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null

  labels = local.common_labels
}

# Input Subscription for Dataflow
resource "google_pubsub_subscription" "input" {
  name    = local.pubsub_input_subscription_name
  topic   = google_pubsub_topic.input.name
  project = var.project_id

  ack_deadline_seconds = 600

  enable_message_ordering = var.enable_pubsub_ordering

  expiration_policy {
    ttl = "" # Never expire
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dlq.id
    max_delivery_attempts = 5
  }

  labels = local.common_labels

  depends_on = [google_pubsub_topic_iam_member.dlq_publisher]
}

# Output Subscription for Consumers
resource "google_pubsub_subscription" "output" {
  name    = "${local.pubsub_output_topic_name}-sub"
  topic   = google_pubsub_topic.output.name
  project = var.project_id

  ack_deadline_seconds = 300

  expiration_policy {
    ttl = "" # Never expire
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  labels = local.common_labels
}

# DLQ Subscription
resource "google_pubsub_subscription" "dlq" {
  name    = "${local.pubsub_dlq_topic_name}-sub"
  topic   = google_pubsub_topic.dlq.name
  project = var.project_id

  ack_deadline_seconds = 600

  expiration_policy {
    ttl = "" # Never expire
  }

  labels = local.common_labels
}

# IAM: Allow Pub/Sub to publish to DLQ
resource "google_pubsub_topic_iam_member" "dlq_publisher" {
  topic   = google_pubsub_topic.dlq.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
  project = var.project_id
}
