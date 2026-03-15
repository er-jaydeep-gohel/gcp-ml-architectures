# KMS Keyring
resource "google_kms_key_ring" "keyring" {
  count    = var.enable_cmek ? 1 : 0
  name     = local.kms_keyring_name
  location = var.region
  project  = var.project_id
}

# KMS Crypto Key for Data Encryption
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

# KMS Crypto Key for Model Signing
resource "google_kms_crypto_key" "signing_key" {
  count    = var.enable_model_signing ? 1 : 0
  name     = local.kms_signing_key_name
  key_ring = var.enable_cmek ? google_kms_key_ring.keyring[0].id : google_kms_key_ring.keyring[0].id
  purpose  = "ASYMMETRIC_SIGN"

  version_template {
    algorithm = "RSA_SIGN_PKCS1_4096_SHA512"
  }

  lifecycle {
    prevent_destroy = true
  }

  labels = local.common_labels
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

# Grant Pub/Sub service account access to KMS key
resource "google_kms_crypto_key_iam_member" "pubsub_key_user" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

# Grant Edge Agent access to signing key for verification
resource "google_kms_crypto_key_iam_member" "edge_signing_verifier" {
  count         = var.enable_model_signing ? 1 : 0
  crypto_key_id = google_kms_crypto_key.signing_key[0].id
  role          = "roles/cloudkms.signerVerifier"
  member        = "serviceAccount:${google_service_account.edge_agent.email}"
}

data "google_project" "project" {
  project_id = var.project_id
}
