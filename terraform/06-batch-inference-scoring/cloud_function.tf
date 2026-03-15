# Archive function source code
data "archive_file" "function_source" {
  type        = "zip"
  source_dir  = "${path.module}/function"
  output_path = "${path.module}/.terraform/function.zip"
}

# Upload function source to GCS
resource "google_storage_bucket_object" "function_source" {
  name   = "function-${data.archive_file.function_source.output_md5}.zip"
  bucket = google_storage_bucket.functions.name
  source = data.archive_file.function_source.output_path
}

# Cloud Function Gen2
resource "google_cloudfunctions2_function" "submit_batch_job" {
  name        = local.function_name
  location    = var.region
  project     = var.project_id
  description = "Submits Vertex AI Batch Prediction jobs"

  build_config {
    runtime     = "python311"
    entry_point = "submit_batch_job"

    source {
      storage_source {
        bucket = google_storage_bucket.functions.name
        object = google_storage_bucket_object.function_source.name
      }
    }
  }

  service_config {
    max_instance_count    = 10
    min_instance_count    = 0
    available_memory      = "256M"
    timeout_seconds       = 540
    service_account_email = google_service_account.function.email

    environment_variables = {
      PROJECT_ID        = var.project_id
      REGION            = var.region
      BATCH_SA_EMAIL    = google_service_account.batch.email
      INPUT_DATASET     = google_bigquery_dataset.input.dataset_id
      INPUT_TABLE       = google_bigquery_table.input.table_id
      OUTPUT_DATASET    = google_bigquery_dataset.output.dataset_id
      OUTPUT_TABLE      = google_bigquery_table.output.table_id
      ERROR_BUCKET      = google_storage_bucket.errors.name
      MACHINE_TYPE      = var.batch_machine_type
      MAX_REPLICA_COUNT = var.max_replica_count
      TIMEOUT_HOURS     = var.batch_timeout_hours
      PUBSUB_TOPIC      = google_pubsub_topic.batch_events.id
      ENABLE_PRIVATE_IP = var.enable_private_ip
      NETWORK           = var.enable_private_ip ? google_compute_network.vpc.id : ""
    }

    vpc_connector                 = var.enable_private_ip ? google_vpc_access_connector.connector[0].id : null
    vpc_connector_egress_settings = var.enable_private_ip ? "ALL_TRAFFIC" : null
  }

  labels = local.common_labels

  depends_on = [
    google_project_iam_member.function_vertex_admin,
    google_pubsub_topic_iam_member.function_publisher
  ]
}

# VPC Access Connector for Cloud Functions
resource "google_vpc_access_connector" "connector" {
  count   = var.enable_private_ip ? 1 : 0
  name    = "${local.safe_base_name}-connector"
  region  = var.region
  project = var.project_id

  subnet {
    name       = google_compute_subnetwork.subnet.name
    project_id = var.project_id
  }

  machine_type  = "e2-micro"
  min_instances = 2
  max_instances = 3
}
