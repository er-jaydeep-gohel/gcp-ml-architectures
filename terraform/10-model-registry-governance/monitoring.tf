# Log Metric: Model Registrations
resource "google_logging_metric" "model_registrations" {
  name    = "${local.safe_base_name}-registrations"
  project = var.project_id

  filter = <<-EOT
    resource.type="aiplatform.googleapis.com/Model"
    protoPayload.methodName="google.cloud.aiplatform.v1.ModelService.UploadModel"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "model_name"
      value_type  = "STRING"
      description = "Model name"
    }
  }

  label_extractors = {
    "model_name" = "EXTRACT(resource.labels.model_name)"
  }
}

# Log Metric: Model Deployments
resource "google_logging_metric" "model_deployments" {
  name    = "${local.safe_base_name}-deployments"
  project = var.project_id

  filter = <<-EOT
    resource.type="aiplatform.googleapis.com/Endpoint"
    protoPayload.methodName="google.cloud.aiplatform.v1.EndpointService.DeployModel"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "endpoint_id"
      value_type  = "STRING"
      description = "Endpoint ID"
    }
  }

  label_extractors = {
    "endpoint_id" = "EXTRACT(resource.labels.endpoint_id)"
  }
}

# Alert Policy: High Registration Rate
resource "google_monitoring_alert_policy" "high_registration_rate" {
  display_name = "${local.safe_base_name}-high-registration-rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Model registration rate > 10/hour"

    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_registrations.name}\""
      duration        = "3600s"
      comparison      = "COMPARISON_GT"
      threshold_value = 10

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  user_labels = local.common_labels
}

# Notification Channel: Email
resource "google_monitoring_notification_channel" "email" {
  display_name = "${local.safe_base_name}-email-channel"
  type         = "email"
  project      = var.project_id

  labels = {
    email_address = "ml-ops@example.com"
  }

  user_labels = local.common_labels
}

# Dashboard for Model Registry
resource "google_monitoring_dashboard" "registry" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Model Registry Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Model Registrations"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_registrations.name}\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_RATE"
                    }
                  }
                }
              }]
            }
          }
        },
        {
          width  = 6
          height = 4
          xPos   = 6
          widget = {
            title = "Model Deployments"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_deployments.name}\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_RATE"
                    }
                  }
                }
              }]
            }
          }
        }
      ]
    }
  })

  project = var.project_id
}
