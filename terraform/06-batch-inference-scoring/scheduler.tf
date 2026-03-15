# Cloud Scheduler Job
resource "google_cloud_scheduler_job" "batch_job" {
  name             = local.scheduler_job_name
  description      = "Triggers daily batch prediction job"
  schedule         = var.scheduler_cron
  time_zone        = var.scheduler_timezone
  region           = var.region
  project          = var.project_id
  attempt_deadline = "320s"

  retry_config {
    retry_count          = 3
    max_retry_duration   = "0s"
    min_backoff_duration = "5s"
    max_backoff_duration = "3600s"
    max_doublings        = 5
  }

  http_target {
    http_method = "POST"
    uri         = google_cloudfunctions2_function.submit_batch_job.service_config[0].uri

    oidc_token {
      service_account_email = google_service_account.scheduler.email
      audience              = google_cloudfunctions2_function.submit_batch_job.service_config[0].uri
    }

    headers = {
      "Content-Type" = "application/json"
    }

    body = base64encode(jsonencode({
      model_resource_name = "projects/${var.project_id}/locations/${var.region}/models/YOUR_MODEL_ID"
      job_display_name    = "daily-batch-prediction"
    }))
  }

  depends_on = [
    google_cloudfunctions2_function_iam_member.scheduler_invoker
  ]
}
