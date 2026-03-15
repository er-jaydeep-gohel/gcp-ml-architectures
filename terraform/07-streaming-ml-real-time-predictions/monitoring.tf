# Log Metric: Dataflow System Lag
resource "google_logging_metric" "dataflow_system_lag" {
  name    = "${local.safe_base_name}-system-lag"
  project = var.project_id

  filter = <<-EOT
    resource.type="dataflow_step"
    metric.type="dataflow.googleapis.com/job/system_lag"
  EOT

  metric_descriptor {
    metric_kind = "GAUGE"
    value_type  = "INT64"
    unit        = "s"

    labels {
      key         = "job_id"
      value_type  = "STRING"
      description = "Dataflow job ID"
    }
  }

  label_extractors = {
    "job_id" = "EXTRACT(resource.labels.job_id)"
  }
}

# Log Metric: Dataflow Errors
resource "google_logging_metric" "dataflow_errors" {
  name    = "${local.safe_base_name}-errors"
  project = var.project_id

  filter = <<-EOT
    resource.type="dataflow_step"
    severity="ERROR"
  EOT

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"

    labels {
      key         = "job_id"
      value_type  = "STRING"
      description = "Dataflow job ID"
    }
  }

  label_extractors = {
    "job_id" = "EXTRACT(resource.labels.job_id)"
  }
}

# Alert Policy: High System Lag
resource "google_monitoring_alert_policy" "high_system_lag" {
  display_name = "${local.safe_base_name}-high-system-lag"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "System lag > 5 minutes"

    condition_threshold {
      filter          = "resource.type=\"dataflow_step\" AND metric.type=\"dataflow.googleapis.com/job/system_lag\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 300

      aggregations {
        alignment_period   = "60s"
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

# Alert Policy: High Error Rate
resource "google_monitoring_alert_policy" "high_error_rate" {
  display_name = "${local.safe_base_name}-high-error-rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Error rate > 5%"

    condition_threshold {
      filter          = "resource.type=\"dataflow_step\" AND metric.type=\"logging.googleapis.com/user/${google_logging_metric.dataflow_errors.name}\""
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

# Dashboard for Streaming Pipeline
resource "google_monitoring_dashboard" "streaming_pipeline" {
  dashboard_json = jsonencode({
    displayName = "${local.safe_base_name} Streaming Pipeline Dashboard"
    mosaicLayout = {
      columns = 12
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "System Lag"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"dataflow_step\" AND metric.type=\"dataflow.googleapis.com/job/system_lag\""
                    aggregation = {
                      alignmentPeriod  = "60s"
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
            title = "Throughput (Elements/sec)"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"dataflow_step\" AND metric.type=\"dataflow.googleapis.com/job/element_count\""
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
          yPos   = 4
          widget = {
            title = "Worker Count"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"dataflow_job\" AND metric.type=\"dataflow.googleapis.com/job/current_num_vcpus\""
                    aggregation = {
                      alignmentPeriod  = "60s"
                      perSeriesAligner = "ALIGN_MEAN"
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
            title = "Error Rate"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.dataflow_errors.name}\""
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
