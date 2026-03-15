output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "vpc_name" {
  description = "VPC Network name"
  value       = google_compute_network.vpc.name
}

output "endpoint_id" {
  description = "Vertex AI Endpoint ID"
  value       = google_vertex_ai_endpoint.main.id
}

output "endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.main.name
}

output "artifact_registry_id" {
  description = "Artifact Registry repository ID"
  value       = google_artifact_registry_repository.main.id
}

output "artifact_registry_name" {
  description = "Artifact Registry repository name"
  value       = google_artifact_registry_repository.main.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_logs_name" {
  description = "Logs bucket name"
  value       = google_storage_bucket.logs.name
}

output "bq_dataset_predictions_id" {
  description = "Predictions BigQuery dataset ID"
  value       = var.enable_request_logging ? google_bigquery_dataset.predictions[0].dataset_id : null
}

output "bq_table_payload_logs_id" {
  description = "Payload logs table ID"
  value       = var.enable_request_logging ? google_bigquery_table.payload_logs[0].table_id : null
}

output "serving_service_account_email" {
  description = "Serving service account email"
  value       = google_service_account.serving.email
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}
