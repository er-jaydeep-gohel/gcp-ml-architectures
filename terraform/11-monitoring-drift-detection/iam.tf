# Service Account for Model Monitoring
resource "google_service_account" "monitoring" {
  account_id   = local.sa_monitoring_name
  display_name = "Model Monitoring Service Account"
  project      = var.project_id
}

# Monitoring SA: Vertex AI User
resource "google_project_iam_member" "monitoring_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.monitoring.email}"
}

# Monitoring SA: Storage Object Admin (logs bucket)
resource "google_storage_bucket_iam_member" "monitoring_logs_admin" {
  bucket = google_storage_bucket.monitoring_logs.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.monitoring.email}"
}

# Monitoring SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "monitoring_bq_editor" {
  dataset_id = google_bigquery_dataset.monitoring.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.monitoring.email}"
  project    = var.project_id
}

# Monitoring SA: BigQuery Job User
resource "google_project_iam_member" "monitoring_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.monitoring.email}"
}

# Grant Vertex AI Service Agent access to BigQuery (required for logging)
resource "google_project_iam_member" "vertex_agent_bq" {
  project = var.project_id
  role    = "roles/bigquery.admin" # Can be scoped down to dataEditor on dataset
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-aiplatform.iam.gserviceaccount.com"
}
