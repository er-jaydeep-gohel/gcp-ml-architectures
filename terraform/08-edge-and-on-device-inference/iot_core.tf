# Note: IoT Core is deprecated. For production use, consider:
# 1. Cloud Run for device management API
# 2. Firestore for device registry
# 3. Pub/Sub for device communication

# Device Registry in Firestore (alternative to IoT Core)
# This would be implemented via Cloud Run API + Firestore

# For this template, we'll use Pub/Sub topics for device communication
# and document the manual device registration process in README

# Placeholder: In production, implement custom device registry using:
# - Cloud Run API for device registration
# - Firestore for device state storage
# - Pub/Sub for bidirectional communication


# # IoT Core Device Registry
# resource "google_cloudiot_registry" "device_registry" {
#   name    = local.iot_registry_name
#   project = var.project_id
#   region  = var.region

#   event_notification_configs {
#     pubsub_topic_name = google_pubsub_topic.telemetry.id
#   }

#   state_notification_config {
#     pubsub_topic_name = google_pubsub_topic.commands.id
#   }

#   mqtt_config {
#     mqtt_enabled_state = "MQTT_ENABLED"
#   }

#   http_config {
#     http_enabled_state = "HTTP_ENABLED"
#   }

#   log_level = "INFO"

#   credentials {
#     public_key_certificate = {
#       format      = "X509_CERTIFICATE_PEM"
#       certificate = file("${path.module}/certs/root_ca.pem")
#     }
#   }
# }
