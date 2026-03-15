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

output "subnet_name" {
  description = "Subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "artifact_registry_id" {
  description = "Artifact Registry repository ID"
  value       = google_artifact_registry_repository.main.id
}

output "artifact_registry_name" {
  description = "Artifact Registry repository name"
  value       = google_artifact_registry_repository.main.name
}

output "bucket_checkpoints_name" {
  description = "Checkpoints bucket name"
  value       = google_storage_bucket.checkpoints.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_data_name" {
  description = "Training data bucket name"
  value       = google_storage_bucket.data.name
}

output "bucket_tensorboard_name" {
  description = "TensorBoard logs bucket name"
  value       = google_storage_bucket.tensorboard.name
}

output "tensorboard_id" {
  description = "Vertex AI TensorBoard ID"
  value       = var.enable_tensorboard ? google_vertex_ai_tensorboard.main[0].id : null
}

output "tensorboard_name" {
  description = "Vertex AI TensorBoard name"
  value       = var.enable_tensorboard ? google_vertex_ai_tensorboard.main[0].name : null
}

output "training_service_account_email" {
  description = "Training service account email"
  value       = google_service_account.training.email
}

output "vizier_service_account_email" {
  description = "Vizier service account email"
  value       = google_service_account.vizier.email
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}
