output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "vpc_name" {
  description = "VPC Network name"
  value       = google_compute_network.vpc.name
}

output "artifact_registry_id" {
  description = "Artifact Registry repository ID"
  value       = google_artifact_registry_repository.main.id
}

output "artifact_registry_name" {
  description = "Artifact Registry repository name"
  value       = google_artifact_registry_repository.main.name
}

output "bucket_pipeline_name" {
  description = "Pipeline artifacts bucket name"
  value       = google_storage_bucket.pipeline.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_data_name" {
  description = "Training data bucket name"
  value       = google_storage_bucket.data.name
}

output "bq_dataset_training_id" {
  description = "Training BigQuery dataset ID"
  value       = google_bigquery_dataset.training.dataset_id
}

output "bq_table_train_data_id" {
  description = "Train data table ID"
  value       = google_bigquery_table.train_data.table_id
}

output "bq_table_test_data_id" {
  description = "Test data table ID"
  value       = google_bigquery_table.test_data.table_id
}

output "pipeline_service_account_email" {
  description = "Pipeline service account email"
  value       = google_service_account.pipeline.email
}

output "training_service_account_email" {
  description = "Training service account email"
  value       = google_service_account.training.email
}

output "cloudbuild_service_account_email" {
  description = "Cloud Build service account email"
  value       = google_service_account.cloudbuild.email
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}
