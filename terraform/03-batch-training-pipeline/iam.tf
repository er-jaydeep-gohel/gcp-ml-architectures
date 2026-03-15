# Pipeline Service Account
resource "google_service_account" "pipeline" {
  account_id   = local.sa_pipeline_name
  display_name = "Pipeline Service Account"
  description  = "Service account for Vertex AI Pipelines"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Training Service Account
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "Training Service Account"
  description  = "Service account for training jobs"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Cloud Build Service Account
resource "google_service_account" "cloudbuild" {
  account_id   = local.sa_cloudbuild_name
  display_name = "Cloud Build Service Account"
  description  = "Service account for Cloud Build"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Pipeline permissions
resource "google_project_iam_member" "pipeline_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "pipeline_custom_job_admin" {
  project = var.project_id
  role    = "roles/aiplatform.customCodeServiceAgent"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

# Storage permissions for Pipeline
resource "google_storage_bucket_iam_member" "pipeline_pipeline_bucket" {
  bucket = google_storage_bucket.pipeline.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_storage_bucket_iam_member" "pipeline_models_bucket" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_storage_bucket_iam_member" "pipeline_data_bucket" {
  bucket = google_storage_bucket.data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

# BigQuery permissions for Pipeline
resource "google_bigquery_dataset_iam_member" "pipeline_training" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "pipeline_bigquery_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

# Training job permissions
resource "google_storage_bucket_iam_member" "training_models_bucket" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_data_bucket" {
  bucket = google_storage_bucket.data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_bigquery_dataset_iam_member" "training_training" {
  dataset_id = google_bigquery_dataset.training.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.training.email}"
}

# Cloud Build permissions
resource "google_project_iam_member" "cloudbuild_builder" {
  project = var.project_id
  role    = "roles/cloudbuild.builds.builder"
  member  = "serviceAccount:${google_service_account.cloudbuild.email}"
}

resource "google_artifact_registry_repository_iam_member" "cloudbuild_writer" {
  location   = google_artifact_registry_repository.main.location
  repository = google_artifact_registry_repository.main.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.cloudbuild.email}"
}

resource "google_project_iam_member" "cloudbuild_aiplatform_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.cloudbuild.email}"
}

resource "google_storage_bucket_iam_member" "cloudbuild_pipeline_bucket" {
  bucket = google_storage_bucket.pipeline.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.cloudbuild.email}"
}

# KMS permissions
resource "google_kms_crypto_key_iam_member" "pipeline_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_kms_crypto_key_iam_member" "training_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.training.email}"
}

# Logs Writer
resource "google_project_iam_member" "pipeline_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "training_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# Monitoring Metric Writer
resource "google_project_iam_member" "pipeline_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "training_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}
