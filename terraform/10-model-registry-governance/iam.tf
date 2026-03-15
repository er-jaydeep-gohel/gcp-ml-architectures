# Service Account for Model Registry
resource "google_service_account" "registry" {
  account_id   = local.sa_registry_name
  display_name = "Model Registry Service Account"
  project      = var.project_id
}

# Service Account for Deployment
resource "google_service_account" "deployment" {
  account_id   = local.sa_deployment_name
  display_name = "Model Deployment Service Account"
  project      = var.project_id
}

# Registry SA: Vertex AI User
resource "google_project_iam_member" "registry_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.registry.email}"
}

# Registry SA: Storage Object Admin (models bucket)
resource "google_storage_bucket_iam_member" "registry_models_admin" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.registry.email}"
}

resource "google_storage_bucket_iam_member" "registry_metadata_admin" {
  bucket = google_storage_bucket.metadata.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.registry.email}"
}

# Registry SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "registry_bq_editor" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.registry.email}"
  project    = var.project_id
}

# Registry SA: BigQuery Job User
resource "google_project_iam_member" "registry_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.registry.email}"
}

# Registry SA: Pub/Sub Publisher
resource "google_pubsub_topic_iam_member" "registry_events_publisher" {
  topic   = google_pubsub_topic.model_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.registry.email}"
  project = var.project_id
}

# Deployment SA: Vertex AI Admin
resource "google_project_iam_member" "deployment_vertex_admin" {
  project = var.project_id
  role    = "roles/aiplatform.admin"
  member  = "serviceAccount:${google_service_account.deployment.email}"
}

# Deployment SA: Storage Object Viewer (models bucket)
resource "google_storage_bucket_iam_member" "deployment_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.deployment.email}"
}

# Deployment SA: BigQuery Data Viewer
resource "google_bigquery_dataset_iam_member" "deployment_bq_viewer" {
  dataset_id = google_bigquery_dataset.registry.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.deployment.email}"
  project    = var.project_id
}

# Deployment SA: Pub/Sub Publisher
resource "google_pubsub_topic_iam_member" "deployment_events_publisher" {
  topic   = google_pubsub_topic.model_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.deployment.email}"
  project = var.project_id
}
