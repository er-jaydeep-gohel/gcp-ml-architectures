# Service Account for Serving
resource "google_service_account" "serving" {
  account_id   = local.sa_serving_name
  display_name = "Model Serving Service Account"
  project      = var.project_id
}

# Service Account for Rollback Function
resource "google_service_account" "rollback" {
  account_id   = local.sa_rollback_name
  display_name = "Rollback Function Service Account"
  project      = var.project_id
}

# Serving SA: Vertex AI User
resource "google_project_iam_member" "serving_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Serving SA: Storage Object Viewer (models)
resource "google_storage_bucket_iam_member" "serving_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.serving.email}"
}

# Serving SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "serving_bq_editor" {
  dataset_id = google_bigquery_dataset.experiments.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.serving.email}"
  project    = var.project_id
}

# Serving SA: BigQuery Job User
resource "google_project_iam_member" "serving_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Rollback SA: Vertex AI Admin (to update traffic split)
resource "google_project_iam_member" "rollback_vertex_admin" {
  project = var.project_id
  role    = "roles/aiplatform.admin"
  member  = "serviceAccount:${google_service_account.rollback.email}"
}

# Rollback SA: Logging Writer
resource "google_project_iam_member" "rollback_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.rollback.email}"
}
