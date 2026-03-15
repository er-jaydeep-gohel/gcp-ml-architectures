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

  dynamic "schema_settings" {
    for_each = google_pubsub_schema.events[*].id
    content {
      schema   = schema_settings.value
      encoding = "JSON"
    }
  }

  labels = local.common_labels

  depends_on = [
    google_project_service.required_apis,
    google_kms_crypto_key_iam_member.pubsub_kms
  ]
}

# Pub/Sub Schema for Events
resource "google_pubsub_schema" "events" {
  name    = "${local.pubsub_topic_events_name}-schema"
  type    = "AVRO"
  project = var.project_id
  definition = jsonencode({
    type = "record"
    name = "Event"
    fields = [
      { name = "event_id", type = "string" },
      { name = "event_timestamp", type = "long" },
      { name = "user_id", type = "string" },
      { name = "event_type", type = "string" },
      { name = "properties", type = ["null", "string"], default = null }
    ]
  })

  depends_on = [google_project_service.required_apis]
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

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dlq.id
    max_delivery_attempts = 5
  }

  labels = local.common_labels
}

# Dead Letter Queue Topic
resource "google_pubsub_topic" "dlq" {
  name    = local.pubsub_topic_dlq_name
  project = var.project_id

  message_retention_duration = "604800s" # 7 days

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}

# DLQ Subscription
resource "google_pubsub_subscription" "dlq" {
  name    = "${local.pubsub_topic_dlq_name}-sub"
  topic   = google_pubsub_topic.dlq.name
  project = var.project_id

  ack_deadline_seconds = 600

  expiration_policy {
    ttl = "" # Never expire
  }

  labels = local.common_labels
}
