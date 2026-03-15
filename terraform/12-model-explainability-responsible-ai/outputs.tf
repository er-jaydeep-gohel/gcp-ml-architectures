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
  value       = google_storage_bucket.models.name
}

output "bucket_explanations_name" {
  description = "Explanations bucket name"
  value       = google_storage_bucket.explanations.name
}

output "bucket_fairness_data_name" {
  description = "Fairness data bucket name"
  value       = google_storage_bucket.fairness_data.name
}

output "bq_fairness_dataset" {
  description = "BigQuery fairness dataset ID"
  value       = google_bigquery_dataset.fairness.dataset_id
}

output "bq_fairness_metrics_table" {
  description = "BigQuery fairness metrics table ID"
  value       = google_bigquery_table.fairness_metrics.table_id
}

output "bq_explanations_table" {
  description = "BigQuery explanations table ID"
  value       = google_bigquery_table.explanations.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.explainable_endpoint.name
}

output "explainability_service_account_email" {
  description = "Explainability service account email"
  value       = google_service_account.explainability.email
}

output "fairness_service_account_email" {
  description = "Fairness service account email"
  value       = google_service_account.fairness.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Fairness monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.fairness.id}?project=${var.project_id}"
}
