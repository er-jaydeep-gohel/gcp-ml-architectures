output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "vpc_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "bucket_replay_buffer_name" {
  description = "Replay buffer bucket name"
  value       = google_storage_bucket.replay_buffer.name
}

output "bucket_checkpoints_name" {
  description = "Checkpoints bucket name"
  value       = google_storage_bucket.checkpoints.name
}

output "bucket_logs_name" {
  description = "Logs bucket name"
  value       = google_storage_bucket.logs.name
}

output "tensorboard_name" {
  description = "Vertex AI TensorBoard name"
  value       = google_vertex_ai_tensorboard.tensorboard.name
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.rl_endpoint.name
}

output "training_service_account_email" {
  description = "Training service account email"
  value       = google_service_account.training.email
}

output "serving_service_account_email" {
  description = "Serving service account email"
  value       = google_service_account.serving.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "RL monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.rl.id}?project=${var.project_id}"
}
