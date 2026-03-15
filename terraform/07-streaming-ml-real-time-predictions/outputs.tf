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

output "pubsub_input_topic" {
  description = "Input Pub/Sub topic name"
  value       = google_pubsub_topic.input.name
}

output "pubsub_output_topic" {
  description = "Output Pub/Sub topic name"
  value       = google_pubsub_topic.output.name
}

output "pubsub_dlq_topic" {
  description = "Dead Letter Queue topic name"
  value       = google_pubsub_topic.dlq.name
}

output "pubsub_input_subscription" {
  description = "Input subscription name"
  value       = google_pubsub_subscription.input.name
}

output "bq_predictions_dataset" {
  description = "BigQuery predictions dataset ID"
  value       = google_bigquery_dataset.predictions.dataset_id
}

output "bq_predictions_table" {
  description = "BigQuery predictions table ID"
  value       = google_bigquery_table.predictions.table_id
}

output "bq_dlq_table" {
  description = "BigQuery DLQ table ID"
  value       = google_bigquery_table.dlq.table_id
}

output "bucket_dataflow_temp" {
  description = "Dataflow temp bucket name"
  value       = google_storage_bucket.dataflow_temp.name
}

output "bucket_dataflow_staging" {
  description = "Dataflow staging bucket name"
  value       = google_storage_bucket.dataflow_staging.name
}

output "bucket_models" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "dataflow_service_account_email" {
  description = "Dataflow service account email"
  value       = google_service_account.dataflow.email
}

output "publisher_service_account_email" {
  description = "Publisher service account email"
  value       = google_service_account.publisher.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.streaming_pipeline.id}?project=${var.project_id}"
}
