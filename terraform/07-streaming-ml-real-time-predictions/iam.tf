# Service Account for Dataflow
resource "google_service_account" "dataflow" {
  account_id   = local.sa_dataflow_name
  display_name = "Dataflow Service Account"
  project      = var.project_id
}

# Service Account for Publishers
resource "google_service_account" "publisher" {
  account_id   = local.sa_publisher_name
  display_name = "Event Publisher Service Account"
  project      = var.project_id
}

# Dataflow SA: Dataflow Worker
resource "google_project_iam_member" "dataflow_worker" {
  project = var.project_id
  role    = "roles/dataflow.worker"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Dataflow SA: Pub/Sub Subscriber (input)
resource "google_pubsub_subscription_iam_member" "dataflow_input_subscriber" {
  subscription = google_pubsub_subscription.input.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.dataflow.email}"
  project      = var.project_id
}

# Dataflow SA: Pub/Sub Publisher (output)
resource "google_pubsub_topic_iam_member" "dataflow_output_publisher" {
  topic   = google_pubsub_topic.output.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
  project = var.project_id
}

# Dataflow SA: Pub/Sub Publisher (DLQ)
resource "google_pubsub_topic_iam_member" "dataflow_dlq_publisher" {
  topic   = google_pubsub_topic.dlq.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
  project = var.project_id
}

# Dataflow SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "dataflow_bq_editor" {
  dataset_id = google_bigquery_dataset.predictions.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.dataflow.email}"
  project    = var.project_id
}

# Dataflow SA: BigQuery Job User
resource "google_project_iam_member" "dataflow_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Dataflow SA: Storage Object Admin (temp/staging buckets)
resource "google_storage_bucket_iam_member" "dataflow_temp_admin" {
  bucket = google_storage_bucket.dataflow_temp.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_staging_admin" {
  bucket = google_storage_bucket.dataflow_staging.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

# Dataflow SA: Storage Object Viewer (models bucket)
resource "google_storage_bucket_iam_member" "dataflow_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

# Dataflow SA: Vertex AI User (for endpoint predictions)
resource "google_project_iam_member" "dataflow_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Publisher SA: Pub/Sub Publisher
resource "google_pubsub_topic_iam_member" "publisher_input" {
  topic   = google_pubsub_topic.input.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.publisher.email}"
  project = var.project_id
}

# Grant Dataflow service account to act as Dataflow SA
resource "google_service_account_iam_member" "dataflow_service_account_user" {
  service_account_id = google_service_account.dataflow.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:service-${data.google_project.project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}
