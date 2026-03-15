# KMS Keyring
resource "google_kms_key_ring" "keyring" {
  count    = var.enable_cmek ? 1 : 0
  name     = local.kms_keyring_name
  location = var.region
  project  = var.project_id
}

# KMS Crypto Key
resource "google_kms_crypto_key" "key" {
  count           = var.enable_cmek ? 1 : 0
  name            = local.kms_key_name
  key_ring        = google_kms_key_ring.keyring[0].id
  rotation_period = "7776000s" # 90 days

  lifecycle {
    prevent_destroy = true
  }

  labels = local.common_labels
}

# Grant Vertex AI service account access to KMS key
resource "google_kms_crypto_key_iam_member" "vertex_ai_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-aiplatform.iam.gserviceaccount.com"
}

# Grant GCS service account access to KMS key
resource "google_kms_crypto_key_iam_member" "gcs_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gs-project-accounts.iam.gserviceaccount.com"
}

# Grant BigQuery service account access to KMS key
resource "google_kms_crypto_key_iam_member" "bigquery_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:bq-${data.google_project.project.number}@bigquery-encryption.iam.gserviceaccount.com"
}

data "google_project" "project" {
  project_id = var.project_id
}
