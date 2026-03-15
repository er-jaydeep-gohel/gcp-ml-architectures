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

# Alert Policy: Prediction Drift
resource "google_monitoring_alert_policy" "prediction_drift" {
  display_name = "${local.safe_base_name}-prediction-drift"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Prediction drift detected"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/model_monitoring/drift/prediction_score\""
      duration        = "60s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.drift_threshold

      aggregations {
        alignment_period   = "3600s"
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

# Alert Policy: Feature Skew
resource "google_monitoring_alert_policy" "feature_skew" {
  display_name = "${local.safe_base_name}-feature-skew"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Training-serving skew detected"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/model_monitoring/skew/feature_attribution_score\""
      duration        = "60s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.drift_threshold

      aggregations {
        alignment_period   = "3600s"
        per_series_aligner = "ALIGN_MAX"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  user_labels = local.common_labels
}

# Monitoring Dashboard
resource "google_monitoring_dashboard" "monitoring" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Model Monitoring Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Prediction Drift Score"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/model_monitoring/drift/prediction_score\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_MAX"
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
            title = "Feature Skew Score"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND metric.type=\"aiplatform.googleapis.com/model_monitoring/skew/feature_attribution_score\""
                    aggregation = {
                      alignmentPeriod  = "3600s"
                      perSeriesAligner = "ALIGN_MAX"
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
