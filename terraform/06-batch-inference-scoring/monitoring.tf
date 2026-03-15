# Log Metric: Batch Job Failures
resource "google_logging_metric" "batch_job_failures" {
  name    = "${local.safe_base_name}-batch-failures"
  project = var.project_id

  filter = <<-EOT
    resource.type="aiplatform.googleapis.com/BatchPredictionJob"
    severity="ERROR"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "job_id"
      value_type  = "STRING"
      description = "Batch job ID"
    }
  }

  label_extractors = {
    "job_id" = "EXTRACT(resource.labels.job_id)"
  }
}

# Alert Policy: High Error Rate
resource "google_monitoring_alert_policy" "high_error_rate" {
  count        = var.enable_error_notifications ? 1 : 0
  display_name = "${local.safe_base_name}-high-error-rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Batch job error rate > 5%"

    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/BatchPredictionJob\" AND metric.type=\"logging.googleapis.com/user/${google_logging_metric.batch_job_failures.name}\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.05

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.pubsub[0].id]

  alert_strategy {
    auto_close = "86400s" # 1 day
  }

  user_labels = local.common_labels
}

# Notification Channel: Pub/Sub
resource "google_monitoring_notification_channel" "pubsub" {
  count        = var.enable_error_notifications ? 1 : 0
  display_name = "${local.safe_base_name}-pubsub-channel"
  type         = "pubsub"
  project      = var.project_id

  labels = {
    topic = google_pubsub_topic.batch_errors[0].id
  }

  user_labels = local.common_labels
}

# Dashboard for Batch Jobs
resource "google_monitoring_dashboard" "batch_jobs" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Batch Jobs Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Batch Job Status"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/BatchPredictionJob\""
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
            title = "Error Rate"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.batch_job_failures.name}\""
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
