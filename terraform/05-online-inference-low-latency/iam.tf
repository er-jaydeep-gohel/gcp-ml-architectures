# Serving Service Account
resource "google_service_account" "serving" {
  account_id   = local.sa_serving_name
  display_name = "Serving Service Account"
  description  = "Service account for model serving"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Serving permissions
resource "google_project_iam_member" "serving_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Storage permissions for Serving
resource "google_storage_bucket_iam_member" "serving_models" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.serving.email}"
}

resource "google_storage_bucket_iam_member" "serving_logs" {
  bucket = google_storage_bucket.logs.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.serving.email}"
}

# BigQuery permissions for Serving (payload logging)
resource "google_bigquery_dataset_iam_member" "serving_predictions" {
  count = var.enable_request_logging ? 1 : 0

  dataset_id = google_bigquery_dataset.predictions[0].dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.serving.email}"
}

# Artifact Registry permissions
resource "google_artifact_registry_repository_iam_member" "serving_reader" {
  location   = google_artifact_registry_repository.main.location
  repository = google_artifact_registry_repository.main.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.serving.email}"
}

# KMS permissions
resource "google_kms_crypto_key_iam_member" "serving_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.serving.email}"
}

# Logs Writer
resource "google_project_iam_member" "serving_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Monitoring Metric Writer
resource "google_project_iam_member" "serving_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.serving.email}"
}
