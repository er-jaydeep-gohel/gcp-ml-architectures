# Training Service Account
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "Training Service Account"
  description  = "Service account for distributed training jobs"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Vizier Service Account
resource "google_service_account" "vizier" {
  account_id   = local.sa_vizier_name
  display_name = "Vizier Service Account"
  description  = "Service account for Vizier hyperparameter tuning"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Training permissions
resource "google_project_iam_member" "training_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# Storage permissions for Training
resource "google_storage_bucket_iam_member" "training_checkpoints" {
  bucket = google_storage_bucket.checkpoints.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_models" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_data" {
  bucket = google_storage_bucket.data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_tensorboard" {
  bucket = google_storage_bucket.tensorboard.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Artifact Registry permissions
resource "google_artifact_registry_repository_iam_member" "training_reader" {
  location   = google_artifact_registry_repository.main.location
  repository = google_artifact_registry_repository.main.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.training.email}"
}

# # TensorBoard permissions
# resource "google_vertex_ai_tensorboard_iam_member" "training_writer" {
#   count = var.enable_tensorboard ? 1 : 0

#   provider = google-beta

#   tensorboard = google_vertex_ai_tensorboard.main[0].id
#   role        = "roles/aiplatform.tensorboardWriter"
#   member      = "serviceAccount:${google_service_account.training.email}"
# }

# Vizier permissions
resource "google_project_iam_member" "vizier_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.vizier.email}"
}

resource "google_project_iam_member" "vizier_custom_job_admin" {
  project = var.project_id
  role    = "roles/aiplatform.customCodeServiceAgent"
  member  = "serviceAccount:${google_service_account.vizier.email}"
}

# KMS permissions
resource "google_kms_crypto_key_iam_member" "training_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.training.email}"
}

resource "google_kms_crypto_key_iam_member" "vizier_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.vizier.email}"
}

# Logs Writer
resource "google_project_iam_member" "training_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}

resource "google_project_iam_member" "vizier_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.vizier.email}"
}

# Monitoring Metric Writer
resource "google_project_iam_member" "training_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}

resource "google_project_iam_member" "vizier_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.vizier.email}"
}
