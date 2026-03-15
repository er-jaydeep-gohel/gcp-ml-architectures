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

output "gke_cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.federated_cluster.name
}

output "gke_cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = google_container_cluster.federated_cluster.endpoint
  sensitive   = true
}

output "bucket_global_models_name" {
  description = "Global models bucket name"
  value       = google_storage_bucket.global_models.name
}

output "bucket_gradients_name" {
  description = "Gradients bucket name"
  value       = google_storage_bucket.gradients.name
}

output "bq_federated_dataset" {
  description = "BigQuery federated dataset ID"
  value       = google_bigquery_dataset.federated.dataset_id
}

output "bq_training_rounds_table" {
  description = "BigQuery training rounds table ID"
  value       = google_bigquery_table.training_rounds.table_id
}

output "bq_device_metrics_table" {
  description = "BigQuery device metrics table ID"
  value       = google_bigquery_table.device_metrics.table_id
}

output "bq_model_updates_table" {
  description = "BigQuery model updates table ID"
  value       = google_bigquery_table.model_updates.table_id
}

output "aggregation_service_account_email" {
  description = "Aggregation service account email"
  value       = google_service_account.aggregation.email
}

output "training_service_account_email" {
  description = "Training service account email"
  value       = google_service_account.training.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Federated learning monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.federated.id}?project=${var.project_id}"
}

output "confidential_computing_enabled" {
  description = "Whether Confidential Computing is enabled"
  value       = var.enable_confidential_computing
}
