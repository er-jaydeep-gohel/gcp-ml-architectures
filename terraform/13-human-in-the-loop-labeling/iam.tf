# Service Account for Data Labeling
resource "google_service_account" "labeling" {
  account_id   = local.sa_labeling_name
  display_name = "Data Labeling Service Account"
  project      = var.project_id
}

# Labeling SA: Data Labeling Editor
resource "google_project_iam_member" "labeling_editor" {
  project = var.project_id
  role    = "roles/datalabeling.editor"
  member  = "serviceAccount:${google_service_account.labeling.email}"
}

# Labeling SA: Storage Object Viewer (unlabeled data)
resource "google_storage_bucket_iam_member" "labeling_unlabeled_viewer" {
  bucket = google_storage_bucket.unlabeled_data.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.labeling.email}"
}

# Labeling SA: Storage Object Admin (labeled data)
resource "google_storage_bucket_iam_member" "labeling_labeled_admin" {
  bucket = google_storage_bucket.labeled_data.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.labeling.email}"
}

# Labeling SA: Storage Object Viewer (prelabel models)
resource "google_storage_bucket_iam_member" "labeling_models_viewer" {
  bucket = google_storage_bucket.prelabel_models.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.labeling.email}"
}

# Labeling SA: BigQuery Data Editor
resource "google_bigquery_dataset_iam_member" "labeling_bq_editor" {
  dataset_id = google_bigquery_dataset.labeling.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.labeling.email}"
  project    = var.project_id
}

# Labeling SA: BigQuery Job User
resource "google_project_iam_member" "labeling_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.labeling.email}"
}

# Labeling SA: Vertex AI User (for AutoML pre-labeling)
resource "google_project_iam_member" "labeling_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.labeling.email}"
}
