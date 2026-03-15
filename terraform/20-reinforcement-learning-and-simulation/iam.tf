# Service Account for Training
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "RL Training Service Account"
  project      = var.project_id
}

# Service Account for Serving
resource "google_service_account" "serving" {
  account_id   = local.sa_serving_name
  display_name = "RL Serving Service Account"
  project      = var.project_id
}

# Training SA: Vertex AI User
resource "google_project_iam_member" "training_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: Storage Object Admin (replay buffer, checkpoints, logs)
resource "google_storage_bucket_iam_member" "training_replay_admin" {
  bucket = google_storage_bucket.replay_buffer.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_checkpoints_admin" {
  bucket = google_storage_bucket.checkpoints.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_logs_admin" {
  bucket = google_storage_bucket.logs.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Serving SA: Vertex AI User
resource "google_project_iam_member" "serving_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.serving.email}"
}

# Serving SA: Storage Object Viewer (checkpoints/models)
resource "google_storage_bucket_iam_member" "serving_checkpoints_viewer" {
  bucket = google_storage_bucket.checkpoints.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.serving.email}"
}
