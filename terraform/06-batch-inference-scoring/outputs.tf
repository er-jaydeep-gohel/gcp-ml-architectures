output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "vpc_id" {
  description = "VPC Network ID"
  value       = google_compute_network.vpc.id
}

output "subnet_id" {
  description = "Subnet ID"
  value       = google_compute_subnetwork.subnet.id
}

output "bucket_input_name" {
  description = "Input data bucket name"
  value       = google_storage_bucket.input.name
}

output "bucket_output_name" {
  description = "Output results bucket name"
  value       = google_storage_bucket.output.name
}

output "bucket_errors_name" {
  description = "Error files bucket name"
  value       = google_storage_bucket.errors.name
}

output "bucket_models_name" {
  description = "Model artifacts bucket name"
  value       = google_storage_bucket.models.name
}

output "bq_input_dataset" {
  description = "BigQuery input dataset ID"
  value       = google_bigquery_dataset.input.dataset_id
}

output "bq_input_table" {
  description = "BigQuery input table ID"
  value       = google_bigquery_table.input.table_id
}

output "bq_output_dataset" {
  description = "BigQuery output dataset ID"
  value       = google_bigquery_dataset.output.dataset_id
}

output "bq_output_table" {
  description = "BigQuery output table ID"
  value       = google_bigquery_table.output.table_id
}

output "batch_service_account_email" {
  description = "Batch prediction service account email"
  value       = google_service_account.batch.email
}

output "function_name" {
  description = "Cloud Function name"
  value       = google_cloudfunctions2_function.submit_batch_job.name
}

output "function_url" {
  description = "Cloud Function URL"
  value       = google_cloudfunctions2_function.submit_batch_job.service_config[0].uri
}

output "scheduler_job_name" {
  description = "Cloud Scheduler job name"
  value       = google_cloud_scheduler_job.batch_job.name
}

output "pubsub_topic_name" {
  description = "Pub/Sub topic for batch events"
  value       = google_pubsub_topic.batch_events.name
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.batch_jobs.id}?project=${var.project_id}"
}
