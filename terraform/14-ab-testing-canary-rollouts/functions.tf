# Archive rollback function source
data "archive_file" "rollback_function" {
  type        = "zip"
  output_path = "${path.module}/rollback_function.zip"
  source_dir  = "${path.module}/functions/rollback"
}

# Upload function source to GCS
resource "google_storage_bucket_object" "rollback_function" {
  name   = "rollback_function_${data.archive_file.rollback_function.output_md5}.zip"
  bucket = google_storage_bucket.functions.name
  source = data.archive_file.rollback_function.output_path
}

# Cloud Function for Automated Rollback
resource "google_cloudfunctions2_function" "rollback" {
  name        = local.function_rollback_name
  location    = var.region
  project     = var.project_id
  description = "Automated rollback function for canary deployments"

  build_config {
    runtime     = "python311"
    entry_point = "rollback_handler"

    source {
      storage_source {
        bucket = google_storage_bucket.functions.name
        object = google_storage_bucket_object.rollback_function.name
      }
    }
  }

  service_config {
    max_instance_count    = 10
    available_memory      = "256M"
    timeout_seconds       = 60
    service_account_email = google_service_account.rollback.email

    vpc_connector                 = google_vpc_access_connector.connector.id
    vpc_connector_egress_settings = "PRIVATE_RANGES_ONLY"

    environment_variables = {
      PROJECT_ID  = var.project_id
      REGION      = var.region
      ENDPOINT_ID = google_vertex_ai_endpoint.ab_endpoint.name
      ALERT_EMAIL = var.alert_email
    }
  }

  labels = local.common_labels
}
