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

output "bucket_unlabeled_data_name" {
  description = "Unlabeled data bucket name"
  value       = google_storage_bucket.unlabeled_data.name
}

output "bucket_labeled_data_name" {
  description = "Labeled data bucket name"
  value       = google_storage_bucket.labeled_data.name
}

output "bucket_prelabel_models_name" {
  description = "Pre-label models bucket name"
  value       = google_storage_bucket.prelabel_models.name
}

output "bq_labeling_dataset" {
  description = "BigQuery labeling dataset ID"
  value       = google_bigquery_dataset.labeling.dataset_id
}

output "bq_labels_table" {
  description = "BigQuery labels table ID"
  value       = google_bigquery_table.labels.table_id
}

output "bq_quality_metrics_table" {
  description = "BigQuery quality metrics table ID"
  value       = google_bigquery_table.quality_metrics.table_id
}

output "bq_labeler_stats_table" {
  description = "BigQuery labeler stats table ID"
  value       = google_bigquery_table.labeler_stats.table_id
}

output "labeling_service_account_email" {
  description = "Labeling service account email"
  value       = google_service_account.labeling.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Labeling monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.labeling.id}?project=${var.project_id}"
}
