# Service Account for Primary Region Serving
resource "google_service_account" "primary_serving" {
  account_id   = local.sa_primary_serving_name
  display_name = "Primary Region Serving Service Account"
  project      = var.project_id
}

# Service Account for Secondary Region Serving
resource "google_service_account" "secondary_serving" {
  account_id   = local.sa_secondary_serving_name
  display_name = "Secondary Region Serving Service Account"
  project      = var.project_id
}

# Primary SA: Vertex AI User
resource "google_project_iam_member" "primary_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.primary_serving.email}"
}

# Primary SA: Storage Object Viewer (models)
resource "google_storage_bucket_iam_member" "primary_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.primary_serving.email}"
}

# Primary SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "primary_bq_editor" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.primary_serving.email}"
  project    = var.project_id
}

# Primary SA: BigQuery Job User
resource "google_project_iam_member" "primary_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.primary_serving.email}"
}

# Secondary SA: Vertex AI User
resource "google_project_iam_member" "secondary_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.secondary_serving.email}"
}

# Secondary SA: Storage Object Viewer (models)
resource "google_storage_bucket_iam_member" "secondary_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.secondary_serving.email}"
}

# Secondary SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "secondary_bq_editor" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.secondary_serving.email}"
  project    = var.project_id
}

# Secondary SA: BigQuery Job User
resource "google_project_iam_member" "secondary_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.secondary_serving.email}"
}
