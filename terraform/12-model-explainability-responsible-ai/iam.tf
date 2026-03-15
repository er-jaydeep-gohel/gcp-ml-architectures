# Service Account for Explainability
resource "google_service_account" "explainability" {
  account_id   = local.sa_explainability_name
  display_name = "Explainability Service Account"
  project      = var.project_id
}

# Service Account for Fairness Analysis
resource "google_service_account" "fairness" {
  account_id   = local.sa_fairness_name
  display_name = "Fairness Analysis Service Account"
  project      = var.project_id
}

# Explainability SA: Vertex AI User
resource "google_project_iam_member" "explainability_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.explainability.email}"
}

# Explainability SA: Storage Object Viewer (models)
resource "google_storage_bucket_iam_member" "explainability_models_viewer" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.explainability.email}"
}

# Explainability SA: Storage Object Admin (explanations)
resource "google_storage_bucket_iam_member" "explainability_explanations_admin" {
  bucket = google_storage_bucket.explanations.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.explainability.email}"
}

# Explainability SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "explainability_bq_editor" {
  dataset_id = google_bigquery_dataset.fairness.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.explainability.email}"
  project    = var.project_id
}

# Fairness SA: Storage Object Viewer (fairness data)
resource "google_storage_bucket_iam_member" "fairness_data_viewer" {
  bucket = google_storage_bucket.fairness_data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.fairness.email}"
}

# Fairness SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "fairness_bq_editor" {
  dataset_id = google_bigquery_dataset.fairness.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.fairness.email}"
  project    = var.project_id
}

# Fairness SA: BigQuery Job User
resource "google_project_iam_member" "fairness_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.fairness.email}"
}

# Grant Vertex AI Service Agent access to BigQuery
resource "google_project_iam_member" "vertex_agent_bq" {
  project = var.project_id
  role    = "roles/bigquery.admin"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-aiplatform.iam.gserviceaccount.com"
}
