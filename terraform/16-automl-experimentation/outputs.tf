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
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_experiments_name" {
  description = "Experiments bucket name"
  value       = google_storage_bucket.experiments.name
}

output "bq_training_dataset" {
  description = "BigQuery training dataset ID"
  value       = google_bigquery_dataset.training.dataset_id
}

output "bq_customer_churn_table" {
  description = "BigQuery customer churn table ID"
  value       = google_bigquery_table.customer_churn.table_id
}

output "bq_experiment_runs_table" {
  description = "BigQuery experiment runs table ID"
  value       = google_bigquery_table.experiment_runs.table_id
}

output "bq_model_metrics_table" {
  description = "BigQuery model metrics table ID"
  value       = google_bigquery_table.model_metrics.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.automl_endpoint.name
}

output "automl_service_account_email" {
  description = "AutoML service account email"
  value       = google_service_account.automl.email
}

output "experiments_service_account_email" {
  description = "Experiments service account email"
  value       = google_service_account.experiments.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "AutoML monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.automl.id}?project=${var.project_id}"
}
