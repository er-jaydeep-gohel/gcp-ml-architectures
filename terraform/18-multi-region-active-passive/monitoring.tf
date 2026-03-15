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

# Alert Policy: Failover Event
resource "google_monitoring_alert_policy" "failover" {
  display_name = "${local.safe_base_name}-failover-alert"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "CRITICAL: Failover event detected. Primary region is unhealthy and traffic has been routed to secondary region. Investigate primary region immediately."
  }

  conditions {
    display_name = "Primary Region Unhealthy"

    condition_threshold {
      filter          = "resource.type=\"https_lb_rule\" AND metric.type=\"loadbalancing.googleapis.com/https/backend_request_count\" AND metric.label.backend_target_name=\"${local.lb_backend_service_name}\""
      duration        = "60s"
      comparison      = "COMPARISON_LT"
      threshold_value = 1

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  alert_strategy {
    auto_close = "3600s" # 1 hour
  }

  user_labels = local.common_labels
}

# Alert Policy: High Latency
resource "google_monitoring_alert_policy" "high_latency" {
  display_name = "${local.safe_base_name}-high-latency"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "WARNING: Prediction latency is high. Check endpoint health and autoscaling configuration."
  }

  conditions {
    display_name = "High Prediction Latency"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/online/response_count\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 100

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_DELTA"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  alert_strategy {
    auto_close = "1800s" # 30 minutes
  }

  user_labels = local.common_labels
}

# Monitoring Dashboard
resource "google_monitoring_dashboard" "multi_region" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Multi-Region Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Traffic Distribution by Region"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"https_lb_rule\" AND metric.type=\"loadbalancing.googleapis.com/https/request_count\""
                    aggregation = {
                      alignmentPeriod    = "60s"
                      perSeriesAligner   = "ALIGN_RATE"
                      crossSeriesReducer = "REDUCE_SUM"
                      groupByFields      = ["resource.label.backend_target_name"]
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
            title = "Backend Health Status"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"https_lb_rule\" AND metric.type=\"loadbalancing.googleapis.com/https/backend_latencies\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_MEAN"
                      groupByFields    = ["resource.label.backend_target_name"]
                    }
                  }
                }
              }]
            }
          }
        },
        {
          width  = 12
          height = 4
          yPos   = 4
          widget = {
            title = "Prediction Latency (p99)"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/online/prediction_latencies\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_DELTA"
                      groupByFields    = ["resource.label.location"]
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
