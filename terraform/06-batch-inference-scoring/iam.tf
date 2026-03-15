# Service Account for Batch Prediction Jobs
resource "google_service_account" "batch" {
  account_id   = local.sa_batch_name
  display_name = "Batch Prediction Service Account"
  project      = var.project_id
}

# Service Account for Cloud Functions
resource "google_service_account" "function" {
  account_id   = local.sa_function_name
  display_name = "Cloud Function Service Account"
  project      = var.project_id
}

# Service Account for Cloud Scheduler
resource "google_service_account" "scheduler" {
  account_id   = local.sa_scheduler_name
  display_name = "Cloud Scheduler Service Account"
  project      = var.project_id
}

# Batch SA: BigQuery Data Viewer (read input)
resource "google_bigquery_dataset_iam_member" "batch_input_viewer" {
  dataset_id = google_bigquery_dataset.input.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.batch.email}"
  project    = var.project_id
}

# Batch SA: BigQuery Data Editor (write output)
resource "google_bigquery_dataset_iam_member" "batch_output_editor" {
  dataset_id = google_bigquery_dataset.output.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.batch.email}"
  project    = var.project_id
}

# Batch SA: BigQuery Job User
resource "google_project_iam_member" "batch_bigquery_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.batch.email}"
}

# Batch SA: Storage Object Viewer (read models)
resource "google_storage_bucket_iam_member" "batch_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.batch.email}"
}

# Batch SA: Storage Object Admin (write errors)
resource "google_storage_bucket_iam_member" "batch_errors_admin" {
  bucket = google_storage_bucket.errors.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.batch.email}"
}

# Batch SA: Storage Object Viewer (read input from GCS if needed)
resource "google_storage_bucket_iam_member" "batch_input_viewer" {
  bucket = google_storage_bucket.input.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.batch.email}"
}

# Batch SA: Storage Object Admin (write output to GCS if needed)
resource "google_storage_bucket_iam_member" "batch_output_admin" {
  bucket = google_storage_bucket.output.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.batch.email}"
}

# Batch SA: Vertex AI User
resource "google_project_iam_member" "batch_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.batch.email}"
}

# Function SA: Vertex AI Admin (to submit batch jobs)
resource "google_project_iam_member" "function_vertex_admin" {
  project = var.project_id
  role    = "roles/aiplatform.admin"
  member  = "serviceAccount:${google_service_account.function.email}"
}

# Function SA: Pub/Sub Publisher
resource "google_pubsub_topic_iam_member" "function_publisher" {
  topic   = google_pubsub_topic.batch_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.function.email}"
  project = var.project_id
}

# Function SA: Storage Object Viewer (read function code)
resource "google_storage_bucket_iam_member" "function_code_viewer" {
  bucket = google_storage_bucket.functions.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.function.email}"
}

# Scheduler SA: Cloud Functions Invoker
resource "google_cloudfunctions2_function_iam_member" "scheduler_invoker" {
  project        = var.project_id
  location       = var.region
  cloud_function = google_cloudfunctions2_function.submit_batch_job.name
  role           = "roles/cloudfunctions.invoker"
  member         = "serviceAccount:${google_service_account.scheduler.email}"
}

# Allow Pub/Sub to invoke Cloud Function
resource "google_cloudfunctions2_function_iam_member" "pubsub_invoker" {
  project        = var.project_id
  location       = var.region
  cloud_function = google_cloudfunctions2_function.submit_batch_job.name
  role           = "roles/cloudfunctions.invoker"
  member         = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}
