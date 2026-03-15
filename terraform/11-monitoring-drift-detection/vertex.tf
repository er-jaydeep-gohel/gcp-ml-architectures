# Vertex AI Endpoint
resource "google_vertex_ai_endpoint" "endpoint" {
  name         = "${local.safe_base_name}-endpoint"
  display_name = "Monitoring Demo Endpoint"
  description  = "Endpoint for drift detection demo"
  location     = var.region
  project      = var.project_id
  network      = google_compute_network.vpc.id

  encryption_spec {
    kms_key_name = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
  }

  labels = local.common_labels
}

# Note: In a real scenario, you would deploy a model to this endpoint.
# For this template, we create the endpoint and the monitoring job structure.
# The monitoring job requires a deployed model to function fully, but we can define the resource.

# # Model Monitoring Job
# resource "google_vertex_ai_model_deployment_monitoring_job" "monitoring_job" {
#   provider     = google-beta
#   display_name = "${local.safe_base_name}-monitoring-job"
#   location     = var.region
#   project      = var.project_id
#   endpoint     = google_vertex_ai_endpoint.endpoint.name

#   # Sampling strategy
#   logging_sampling_strategy {
#     random_sample_config {
#       sample_rate = var.sampling_rate / 100.0
#     }
#   }

#   # Drift detection config
#   model_deployment_monitoring_objective_configs {
#     deployed_model_id = "deployed_model_id_placeholder" # This would be dynamic in a real deployment

#     objective_config {
#       training_prediction_skew_detection_config {
#         skew_thresholds = {
#           "feature_name" = {
#             value = var.drift_threshold
#           }
#         }
#       }

#       prediction_drift_detection_config {
#         drift_thresholds = {
#           "feature_name" = {
#             value = var.drift_threshold
#           }
#         }
#       }
#     }
#   }

#   # Schedule
#   model_deployment_monitoring_schedule_config {
#     monitor_interval = "${var.monitoring_frequency_hours * 3600}s"
#   }

#   # Alerting config
#   model_monitoring_alert_config {
#     email_alert_config {
#       user_emails = [var.alert_email]
#     }
#     enable_logging = true
#   }

#   # BigQuery destination for logs
#   bigquery_tables {
#     log_source          = "SERVING"
#     log_type            = "PREDICT"
#     bigquery_table_path = "bq://${var.project_id}.${google_bigquery_dataset.monitoring.dataset_id}.${google_bigquery_table.predictions.table_id}"
#   }

#   labels = local.common_labels

#   # Ignore deployed_model_id changes as it's a placeholder
#   lifecycle {
#     ignore_changes = [model_deployment_monitoring_objective_configs]
#   }
# }
