# Zip the source code
data "archive_file" "function_source" {
  type        = "zip"
  source_dir  = "${path.module}/app"
  output_path = "${path.module}/function_source.zip"
}

# Upload source code to bucket
resource "google_storage_bucket_object" "function_source" {
  name   = "source-${data.archive_file.function_source.output_md5}.zip"
  bucket = google_storage_bucket.artifacts.name
  source = data.archive_file.function_source.output_path
}

# Cloud Function (Gen 2) for Model Approval/Validation
resource "google_cloudfunctions2_function" "approval" {
  name        = local.function_approval_name
  location    = var.region
  project     = var.project_id
  description = "Model approval and validation workflow"

  build_config {
    runtime     = "python310"
    entry_point = "main" # Assuming main() is the entry point or there is a flask app
    source {
      storage_source {
        bucket = google_storage_bucket.artifacts.name
        object = google_storage_bucket_object.function_source.name
      }
    }
  }

  service_config {
    max_instance_count = 1
    available_memory   = "256M"
    timeout_seconds    = 60

    # Run as the deployment service account
    service_account_email = google_service_account.deployment.email

    # Connect to VPC
    vpc_connector                 = google_vpc_access_connector.connector.id
    vpc_connector_egress_settings = "PRIVATE_RANGES_ONLY"

    # Internal Only Ingress
    ingress_settings = "ALLOW_INTERNAL_ONLY"

    environment_variables = {
      PROJECT_ID    = var.project_id
      REGION        = var.region
      DATASET_ID    = google_bigquery_dataset.registry.dataset_id
      MODELS_BUCKET = google_storage_bucket.models.name
      EVENTS_TOPIC  = google_pubsub_topic.model_events.name
    }
  }

  labels = local.common_labels
}
