# Notification Channel: Email
resource "google_monitoring_notification_channel" "email" {
  display_name = "${local.safe_base_name}-email-channel"
  type         = "email"
  project      = var.project_id

  labels = {
    email_address = var.alert_email
  }

  user_labels = local.common_labels
}

# Notification Channel: Cloud Function (Rollback)
resource "google_monitoring_notification_channel" "rollback_function" {
  display_name = "${local.safe_base_name}-rollback-channel"
  type         = "webhook_tokenauth"
  project      = var.project_id

  labels = {
    url = google_cloudfunctions2_function.rollback.service_config[0].uri
  }

  user_labels = local.common_labels
}

# Alert Policy: High Error Rate
resource "google_monitoring_alert_policy" "high_error_rate" {
  display_name = "${local.safe_base_name}-high-error-rate"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "Error rate exceeded ${var.error_rate_threshold * 100}%. Triggering automated rollback."
  }

  conditions {
    display_name = "Error rate > threshold"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/error_count\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.error_rate_threshold

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.email.id,
    google_monitoring_notification_channel.rollback_function.id
  ]

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  user_labels = local.common_labels
}

# Alert Policy: High Latency
resource "google_monitoring_alert_policy" "high_latency" {
  display_name = "${local.safe_base_name}-high-latency"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "P99 latency exceeded ${var.latency_threshold_ms}ms. Triggering automated rollback."
  }

  conditions {
    display_name = "Latency p99 > threshold"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/latencies\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.latency_threshold_ms

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_DELTA"
        cross_series_reducer = "REDUCE_PERCENTILE_99"
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.email.id,
    google_monitoring_notification_channel.rollback_function.id
  ]

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  user_labels = local.common_labels
}

# Monitoring Dashboard
resource "google_monitoring_dashboard" "ab_testing" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} A/B Testing Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Traffic Split by Model Version"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/count\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_RATE"
                      groupByFields    = ["metric.label.model_version"]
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
            title = "Error Rate by Model Version"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/error_count\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_RATE"
                      groupByFields    = ["metric.label.model_version"]
                    }
                  }
                }
              }]
              thresholds = [{
                value = var.error_rate_threshold
                label = "Error Threshold"
              }]
            }
          }
        },
        {
          width  = 12
          height = 4
          yPos   = 4
          widget = {
            title = "Latency (P99) by Model Version"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/latencies\""
                    aggregation = {
                      alignmentPeriod    = "60s"
                      perSeriesAligner   = "ALIGN_DELTA"
                      crossSeriesReducer = "REDUCE_PERCENTILE_99"
                      groupByFields      = ["metric.label.model_version"]
                    }
                  }
                }
              }]
              thresholds = [{
                value = var.latency_threshold_ms
                label = "Latency Threshold"
              }]
            }
          }
        }
      ]
    }
  })

  project = var.project_id
}
