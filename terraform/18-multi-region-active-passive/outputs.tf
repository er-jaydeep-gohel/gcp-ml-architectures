output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "primary_region" {
  description = "Primary GCP Region"
  value       = var.primary_region
}

output "secondary_region" {
  description = "Secondary GCP Region"
  value       = var.secondary_region
}

output "vpc_primary_name" {
  description = "Primary VPC network name"
  value       = google_compute_network.vpc_primary.name
}

output "vpc_secondary_name" {
  description = "Secondary VPC network name"
  value       = google_compute_network.vpc_secondary.name
}

output "bucket_models_name" {
  description = "Multi-region models bucket name"
  value       = google_storage_bucket.models.name
}

output "bq_training_dataset" {
  description = "BigQuery training dataset ID"
  value       = google_bigquery_dataset.training.dataset_id
}

output "bq_predictions_table" {
  description = "BigQuery predictions table ID"
  value       = google_bigquery_table.predictions.table_id
}

output "bq_failover_log_table" {
  description = "BigQuery failover log table ID"
  value       = google_bigquery_table.failover_log.table_id
}

output "vertex_endpoint_primary_name" {
  description = "Primary Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.primary.name
}

output "vertex_endpoint_secondary_name" {
  description = "Secondary Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.secondary.name
}

output "load_balancer_ip" {
  description = "Global Load Balancer IP address"
  value       = google_compute_global_address.ml_lb_ip.address
}

output "primary_service_account_email" {
  description = "Primary region service account email"
  value       = google_service_account.primary_serving.email
}

output "secondary_service_account_email" {
  description = "Secondary region service account email"
  value       = google_service_account.secondary_serving.email
}

output "kms_key_primary_id" {
  description = "Primary region KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key_primary[0].id : null
}

output "kms_key_secondary_id" {
  description = "Secondary region KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key_secondary[0].id : null
}

output "dashboard_url" {
  description = "Multi-region monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.multi_region.id}?project=${var.project_id}"
}

output "health_check_interval" {
  description = "Health check interval in seconds"
  value       = var.health_check_interval_sec
}
