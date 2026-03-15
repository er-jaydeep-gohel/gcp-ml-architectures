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

output "bucket_training_data_name" {
  description = "Training data bucket name"
  value       = google_storage_bucket.training_data.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_checkpoints_name" {
  description = "Checkpoints bucket name"
  value       = google_storage_bucket.checkpoints.name
}

output "bq_training_dataset" {
  description = "BigQuery training dataset ID"
  value       = google_bigquery_dataset.training.dataset_id
}

output "bq_training_metrics_table" {
  description = "BigQuery training metrics table ID"
  value       = google_bigquery_table.training_metrics.table_id
}

output "bq_resource_costs_table" {
  description = "BigQuery resource costs table ID"
  value       = google_bigquery_table.resource_costs.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.cost_optimized_endpoint.name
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
  description = "Cost optimization monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.cost_optimization.id}?project=${var.project_id}"
}

output "spot_vms_enabled" {
  description = "Whether Spot VMs are enabled"
  value       = var.enable_spot_vms
}

output "autoscaling_config" {
  description = "Autoscaling configuration"
  value = {
    min_replicas = var.min_replica_count
    max_replicas = var.max_replica_count
  }
}
