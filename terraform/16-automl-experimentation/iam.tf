# Service Account for AutoML
resource "google_service_account" "automl" {
  account_id   = local.sa_automl_name
  display_name = "AutoML Service Account"
  project      = var.project_id
}

# Service Account for Experiments
resource "google_service_account" "experiments" {
  account_id   = local.sa_experiments_name
  display_name = "Experiments Service Account"
  project      = var.project_id
}

# AutoML SA: Vertex AI User
resource "google_project_iam_member" "automl_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.automl.email}"
}

# AutoML SA: BigQuery Data Viewer
resource "google_bigquery_dataset_iam_member" "automl_bq_viewer" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.automl.email}"
  project    = var.project_id
}

# AutoML SA: BigQuery Job User
resource "google_project_iam_member" "automl_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.automl.email}"
}

# AutoML SA: Storage Object Admin (models)
resource "google_storage_bucket_iam_member" "automl_models_admin" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.automl.email}"
}

# Experiments SA: Vertex AI User
resource "google_project_iam_member" "experiments_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.experiments.email}"
}

# Experiments SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "experiments_bq_editor" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.experiments.email}"
  project    = var.project_id
}

# Experiments SA: BigQuery Job User
resource "google_project_iam_member" "experiments_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.experiments.email}"
}

# Experiments SA: Storage Object Admin (experiments)
resource "google_storage_bucket_iam_member" "experiments_bucket_admin" {
  bucket = google_storage_bucket.experiments.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.experiments.email}"
}
