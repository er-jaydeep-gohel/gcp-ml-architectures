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

output "bucket_models_name" {
  description = "Model artifacts bucket name"
  value       = google_storage_bucket.model_artifacts.name
}

output "bucket_logs_name" {
  description = "Monitoring logs bucket name"
  value       = google_storage_bucket.monitoring_logs.name
}

output "bq_monitoring_dataset" {
  description = "BigQuery monitoring dataset ID"
  value       = google_bigquery_dataset.monitoring.dataset_id
}

output "bq_predictions_table" {
  description = "BigQuery predictions table ID"
  value       = google_bigquery_table.predictions.table_id
}

output "bq_drift_metrics_table" {
  description = "BigQuery drift metrics table ID"
  value       = google_bigquery_table.drift_metrics.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.endpoint.name
}

# output "monitoring_job_name" {
#   description = "Model Monitoring Job name"
#   value       = google_vertex_ai_model_deployment_monitoring_job.monitoring_job.display_name
# }

output "monitoring_service_account_email" {
  description = "Monitoring service account email"
  value       = google_service_account.monitoring.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.monitoring.id}?project=${var.project_id}"
}
