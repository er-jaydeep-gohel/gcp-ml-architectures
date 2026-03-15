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

output "vpc_connector_name" {
  description = "Serverless VPC Connector name"
  value       = google_vpc_access_connector.connector.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_functions_name" {
  description = "Functions bucket name"
  value       = google_storage_bucket.functions.name
}

output "bq_experiments_dataset" {
  description = "BigQuery experiments dataset ID"
  value       = google_bigquery_dataset.experiments.dataset_id
}

output "bq_predictions_table" {
  description = "BigQuery predictions table ID"
  value       = google_bigquery_table.predictions.table_id
}

output "bq_metrics_table" {
  description = "BigQuery metrics table ID"
  value       = google_bigquery_table.metrics.table_id
}

output "bq_ab_results_table" {
  description = "BigQuery A/B test results table ID"
  value       = google_bigquery_table.ab_results.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.ab_endpoint.name
}

output "rollback_function_name" {
  description = "Rollback Cloud Function name"
  value       = google_cloudfunctions2_function.rollback.name
}

output "rollback_function_url" {
  description = "Rollback Cloud Function URL"
  value       = google_cloudfunctions2_function.rollback.service_config[0].uri
}

output "serving_service_account_email" {
  description = "Serving service account email"
  value       = google_service_account.serving.email
}

output "rollback_service_account_email" {
  description = "Rollback service account email"
  value       = google_service_account.rollback.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "A/B testing monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.ab_testing.id}?project=${var.project_id}"
}
