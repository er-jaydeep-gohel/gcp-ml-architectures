# Feature Store Service Account
resource "google_service_account" "featurestore" {
  account_id   = local.sa_featurestore_name
  display_name = "Feature Store Service Account"
  description  = "Service account for Feature Store operations"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Dataflow Service Account
resource "google_service_account" "dataflow" {
  account_id   = local.sa_dataflow_name
  display_name = "Dataflow Service Account"
  description  = "Service account for Dataflow pipelines"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Serving Service Account
resource "google_service_account" "serving" {
  account_id   = local.sa_serving_name
  display_name = "Serving Service Account"
  description  = "Service account for model serving"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Feature Store Admin (for CI/CD)
resource "google_project_iam_member" "featurestore_admin" {
  project = var.project_id
  role    = "roles/aiplatform.featurestoreAdmin"
  member  = "serviceAccount:${google_service_account.featurestore.email}"
}

# Feature Store User (for serving)
resource "google_project_iam_member" "serving_featurestore_user" {
  project = var.project_id
  role    = "roles/aiplatform.featurestoreUser"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Dataflow Worker Role
resource "google_project_iam_member" "dataflow_worker" {
  project = var.project_id
  role    = "roles/dataflow.worker"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Storage permissions for Dataflow
resource "google_storage_bucket_iam_member" "dataflow_features" {
  bucket = google_storage_bucket.features.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_temp" {
  bucket = google_storage_bucket.dataflow.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

# BigQuery permissions for Dataflow
resource "google_bigquery_dataset_iam_member" "dataflow_features" {
  dataset_id = google_bigquery_dataset.features.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.dataflow.email}"
}

# Pub/Sub permissions for Dataflow
resource "google_pubsub_subscription_iam_member" "dataflow_events" {
  subscription = google_pubsub_subscription.events.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.dataflow.email}"
}

# Feature Store write permissions for Dataflow
resource "google_project_iam_member" "dataflow_featurestore_user" {
  project = var.project_id
  role    = "roles/aiplatform.featurestoreDataWriter"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# KMS permissions
resource "google_kms_crypto_key_iam_member" "featurestore_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.featurestore.email}"
}

resource "google_kms_crypto_key_iam_member" "dataflow_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.dataflow.email}"
}

# Logs Writer
resource "google_project_iam_member" "dataflow_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Monitoring Metric Writer
resource "google_project_iam_member" "dataflow_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}
