# Log Metric: Device Offline
resource "google_logging_metric" "device_offline" {
  name    = "${local.safe_base_name}-device-offline"
  project = var.project_id

  filter = <<-EOT
    resource.type="cloudiot_device"
    severity="ERROR"
    jsonPayload.event="device_offline"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "device_id"
      value_type  = "STRING"
      description = "Device ID"
    }
  }

  label_extractors = {
    "device_id" = "EXTRACT(resource.labels.device_id)"
  }
}

# Log Metric: Model Update Failures
resource "google_logging_metric" "model_update_failures" {
  name    = "${local.safe_base_name}-model-update-failures"
  project = var.project_id

  filter = <<-EOT
    resource.type="cloudiot_device"
    severity="ERROR"
    jsonPayload.event="model_update_failed"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "device_id"
      value_type  = "STRING"
      description = "Device ID"
    }
  }

  label_extractors = {
    "device_id" = "EXTRACT(resource.labels.device_id)"
  }
}

# Alert Policy: High Device Offline Rate
resource "google_monitoring_alert_policy" "high_offline_rate" {
  display_name = "${local.safe_base_name}-high-offline-rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Device offline rate > 10%"

    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.device_offline.name}\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.1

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

# Alert Policy: Model Update Failures
resource "google_monitoring_alert_policy" "model_update_failures" {
  display_name = "${local.safe_base_name}-model-update-failures"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Model update failure rate > 5%"

    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_update_failures.name}\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.05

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
    email_address = "alerts@example.com"
  }

  user_labels = local.common_labels
}

# Dashboard for Edge Devices
resource "google_monitoring_dashboard" "edge_devices" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Edge Devices Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Device Online Status"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"cloudiot_device\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_COUNT"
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
            title = "Inference Latency (P95)"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"cloudiot_device\" AND metric.type=\"custom.googleapis.com/edge/inference_latency\""
                    aggregation = {
                      alignmentPeriod    = "60s"
                      perSeriesAligner   = "ALIGN_DELTA"
                      crossSeriesReducer = "REDUCE_PERCENTILE_95"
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
          yPos   = 4
          widget = {
            title = "Model Update Success Rate"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_update_failures.name}\""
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
          yPos   = 4
          widget = {
            title = "Device Temperature"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"cloudiot_device\" AND metric.type=\"custom.googleapis.com/edge/temperature\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_MEAN"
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
