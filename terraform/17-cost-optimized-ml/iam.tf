# Service Account for Training
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "Training Service Account"
  project      = var.project_id
}

# Service Account for Serving
resource "google_service_account" "serving" {
  account_id   = local.sa_serving_name
  display_name = "Serving Service Account"
  project      = var.project_id
}

# Training SA: Vertex AI User
resource "google_project_iam_member" "training_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: Storage Object Admin (training data, models, checkpoints)
resource "google_storage_bucket_iam_member" "training_data_admin" {
  bucket = google_storage_bucket.training_data.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_models_admin" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_checkpoints_admin" {
  bucket = google_storage_bucket.checkpoints.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "training_bq_editor" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.training.email}"
  project    = var.project_id
}

# Training SA: BigQuery Job User
resource "google_project_iam_member" "training_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.training.email}"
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

# Serving SA: BigQuery Data Editor (for logging predictions)
resource "google_bigquery_dataset_iam_member" "serving_bq_editor" {
  dataset_id = google_bigquery_dataset.training.dataset_id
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
