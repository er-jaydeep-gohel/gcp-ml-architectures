# Service Account for Aggregation
resource "google_service_account" "aggregation" {
  account_id   = local.sa_aggregation_name
  display_name = "Federated Aggregation Service Account"
  project      = var.project_id
}

# Service Account for Training Orchestration
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "Federated Training Service Account"
  project      = var.project_id
}

# Aggregation SA: Storage Object Admin (global models)
resource "google_storage_bucket_iam_member" "aggregation_models_admin" {
  bucket = google_storage_bucket.global_models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.aggregation.email}"
}

# Aggregation SA: Storage Object Viewer (gradients)
resource "google_storage_bucket_iam_member" "aggregation_gradients_viewer" {
  bucket = google_storage_bucket.gradients.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.aggregation.email}"
}

# Aggregation SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "aggregation_bq_editor" {
  dataset_id = google_bigquery_dataset.federated.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.aggregation.email}"
  project    = var.project_id
}

# Aggregation SA: BigQuery Job User
resource "google_project_iam_member" "aggregation_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.aggregation.email}"
}

# Training SA: Storage Object Viewer (global models)
resource "google_storage_bucket_iam_member" "training_models_viewer" {
  bucket = google_storage_bucket.global_models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: Storage Object Admin (gradients)
resource "google_storage_bucket_iam_member" "training_gradients_admin" {
  bucket = google_storage_bucket.gradients.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "training_bq_editor" {
  dataset_id = google_bigquery_dataset.federated.dataset_id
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

# Workload Identity Binding for Aggregation
resource "google_service_account_iam_member" "aggregation_workload_identity" {
  service_account_id = google_service_account.aggregation.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[default/aggregation-sa]"
}

# Workload Identity Binding for Training
resource "google_service_account_iam_member" "training_workload_identity" {
  service_account_id = google_service_account.training.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[default/training-sa]"
}
