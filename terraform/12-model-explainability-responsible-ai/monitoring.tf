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

# Alert Policy: Fairness Degradation
resource "google_monitoring_alert_policy" "fairness_degradation" {
  display_name = "${local.safe_base_name}-fairness-degradation"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "Fairness metric (demographic parity) has exceeded threshold of ${var.fairness_threshold}. Review model fairness and consider retraining."
  }

  conditions {
    display_name = "Demographic parity exceeds threshold"

    condition_threshold {
      filter          = "resource.type=\"global\" AND metric.type=\"custom.googleapis.com/fairness/demographic_parity\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.fairness_threshold

      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_MAX"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  user_labels = local.common_labels
}

# Monitoring Dashboard
resource "google_monitoring_dashboard" "fairness" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Fairness Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Demographic Parity by Group"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"global\" AND metric.type=\"custom.googleapis.com/fairness/demographic_parity\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_MEAN"
                      groupByFields    = ["metric.label.protected_attribute"]
                    }
                  }
                }
              }]
              thresholds = [{
                value = var.fairness_threshold
                label = "Fairness Threshold"
              }]
            }
          }
        },
        {
          width  = 6
          height = 4
          xPos   = 6
          widget = {
            title = "Explanation Approximation Error"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"global\" AND metric.type=\"custom.googleapis.com/explainability/approximation_error\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_MEAN"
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
            title = "Accuracy by Protected Group"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"global\" AND metric.type=\"custom.googleapis.com/fairness/accuracy\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_MEAN"
                      groupByFields    = ["metric.label.group_value"]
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
