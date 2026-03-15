output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_tflite_name" {
  description = "TFLite models bucket name"
  value       = google_storage_bucket.tflite.name
}

output "bucket_edge_logs_name" {
  description = "Edge logs bucket name"
  value       = google_storage_bucket.edge_logs.name
}

output "bq_edge_logs_dataset" {
  description = "BigQuery edge logs dataset ID"
  value       = google_bigquery_dataset.edge_logs.dataset_id
}

output "bq_inference_logs_table" {
  description = "BigQuery inference logs table ID"
  value       = google_bigquery_table.inference_logs.table_id
}

output "bq_device_metrics_table" {
  description = "BigQuery device metrics table ID"
  value       = google_bigquery_table.device_metrics.table_id
}

output "artifact_registry_name" {
  description = "Artifact Registry repository name"
  value       = google_artifact_registry_repository.edge_containers.name
}

output "artifact_registry_url" {
  description = "Artifact Registry repository URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.edge_containers.name}"
}

output "device_registry_note" {
  description = "Device registry implementation note"
  value       = "Implement custom device registry using Cloud Run + Firestore"
}

output "pubsub_telemetry_topic" {
  description = "Telemetry Pub/Sub topic name"
  value       = google_pubsub_topic.telemetry.name
}

output "pubsub_commands_topic" {
  description = "Commands Pub/Sub topic name"
  value       = google_pubsub_topic.commands.name
}

output "edge_agent_service_account_email" {
  description = "Edge agent service account email"
  value       = google_service_account.edge_agent.email
}

output "training_service_account_email" {
  description = "Training service account email"
  value       = google_service_account.training.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "kms_signing_key_id" {
  description = "KMS signing key ID"
  value       = var.enable_model_signing ? google_kms_crypto_key.signing_key[0].id : null
}

output "dashboard_url" {
  description = "Monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.edge_devices.id}?project=${var.project_id}"
}

output "vpc_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Subnet name"
  value       = google_compute_subnetwork.subnet.name
}
