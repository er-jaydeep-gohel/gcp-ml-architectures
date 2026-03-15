# Dataflow Service Account
resource "google_service_account" "dataflow" {
  account_id   = local.sa_dataflow_name
  display_name = "Dataflow Service Account"
  description  = "Service account for Dataflow pipelines"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Dataflow Worker Role
resource "google_project_iam_member" "dataflow_worker" {
  project = var.project_id
  role    = "roles/dataflow.worker"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

# Storage Object Admin (for GCS buckets)
resource "google_storage_bucket_iam_member" "dataflow_raw" {
  bucket = google_storage_bucket.raw.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_processed" {
  bucket = google_storage_bucket.processed.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_curated" {
  bucket = google_storage_bucket.curated.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_dlq" {
  bucket = google_storage_bucket.dlq.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_temp" {
  bucket = google_storage_bucket.dataflow.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

# BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "dataflow_raw" {
  dataset_id = google_bigquery_dataset.raw.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_bigquery_dataset_iam_member" "dataflow_curated" {
  dataset_id = google_bigquery_dataset.curated.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.dataflow.email}"
}

# Pub/Sub Subscriber
resource "google_pubsub_subscription_iam_member" "dataflow_events" {
  subscription = google_pubsub_subscription.events.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.dataflow.email}"
}

# Pub/Sub Publisher (for DLQ)
resource "google_pubsub_topic_iam_member" "dataflow_dlq" {
  topic  = google_pubsub_topic.dlq.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

# KMS Encrypt/Decrypt
resource "google_kms_crypto_key_iam_member" "dataflow_kms" {
  count = var.enable_cmek ? 1 : 0

  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.dataflow.email}"
}

# DLP User (for PII masking)
resource "google_project_iam_member" "dataflow_dlp" {
  project = var.project_id
  role    = "roles/dlp.user"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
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
