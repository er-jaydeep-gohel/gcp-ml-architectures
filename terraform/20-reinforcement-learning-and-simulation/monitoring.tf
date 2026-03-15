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

# Alert Policy: Training Job Failure
resource "google_monitoring_alert_policy" "training_failure" {
  display_name = "${local.safe_base_name}-training-failure"
  project      = var.project_id
  combiner     = "OR"

  documentation {
    content = "RL training job has failed. Check training logs and retry."
  }

  conditions {
    display_name = "Training Job Failed"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/CustomJob\" AND metric.type=\"aiplatform.googleapis.com/custom_job/error_count\""
      duration        = "60s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0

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

# Monitoring Dashboard
resource "google_monitoring_dashboard" "rl" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} RL Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Training Job Status"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/CustomJob\" AND metric.type=\"aiplatform.googleapis.com/custom_job/completion_count\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_DELTA"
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
            title = "Prediction Latency"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/prediction/online/prediction_latencies\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_DELTA"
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
