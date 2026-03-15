# Service Account for Edge Agents
resource "google_service_account" "edge_agent" {
  account_id   = local.sa_edge_agent_name
  display_name = "Edge Agent Service Account"
  project      = var.project_id
}

# Service Account for Training
resource "google_service_account" "training" {
  account_id   = local.sa_training_name
  display_name = "Model Training Service Account"
  project      = var.project_id
}

# Edge Agent SA: Storage Object Viewer (download models)
resource "google_storage_bucket_iam_member" "edge_tflite_viewer" {
  bucket = google_storage_bucket.tflite.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.edge_agent.email}"
}

# Edge Agent SA: Storage Object Admin (upload logs)
resource "google_storage_bucket_iam_member" "edge_logs_admin" {
  bucket = google_storage_bucket.edge_logs.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.edge_agent.email}"
}

# Edge Agent SA: Pub/Sub Publisher (telemetry)
resource "google_pubsub_topic_iam_member" "edge_telemetry_publisher" {
  topic   = google_pubsub_topic.telemetry.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.edge_agent.email}"
  project = var.project_id
}

# Edge Agent SA: Pub/Sub Subscriber (commands)
resource "google_pubsub_subscription_iam_member" "edge_commands_subscriber" {
  subscription = google_pubsub_subscription.commands.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.edge_agent.email}"
  project      = var.project_id
}

# Edge Agent SA: BigQuery Data Editor (upload logs)
resource "google_bigquery_dataset_iam_member" "edge_bq_editor" {
  dataset_id = google_bigquery_dataset.edge_logs.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.edge_agent.email}"
  project    = var.project_id
}

# Edge Agent SA: BigQuery Job User
resource "google_project_iam_member" "edge_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.edge_agent.email}"
}

# Edge Agent SA: Logging Writer
resource "google_project_iam_member" "edge_logging_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.edge_agent.email}"
}

# Training SA: Vertex AI User
resource "google_project_iam_member" "training_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: Storage Object Admin (upload models)
resource "google_storage_bucket_iam_member" "training_models_admin" {
  bucket = google_storage_bucket.models.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_tflite_admin" {
  bucket = google_storage_bucket.tflite.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# Training SA: Artifact Registry Writer
resource "google_artifact_registry_repository_iam_member" "training_registry_writer" {
  repository = google_artifact_registry_repository.edge_containers.name
  location   = var.region
  project    = var.project_id
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.training.email}"
}
