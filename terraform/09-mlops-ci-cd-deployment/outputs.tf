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

output "artifact_registry_url" {
  description = "Artifact Registry repository URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.main.name}"
}

output "bucket_artifacts_name" {
  description = "Artifacts bucket name"
  value       = google_storage_bucket.artifacts.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_staging_name" {
  description = "Staging bucket name"
  value       = google_storage_bucket.staging.name
}

output "cloudbuild_service_account_email" {
  description = "Cloud Build service account email"
  value       = google_service_account.cloudbuild.email
}

output "pipeline_service_account_email" {
  description = "Pipeline service account email"
  value       = google_service_account.pipeline.email
}

output "deploy_service_account_email" {
  description = "Deployment service account email"
  value       = google_service_account.deploy.email
}

output "github_actions_service_account_email" {
  description = "GitHub Actions service account email"
  value       = var.enable_workload_identity_federation ? google_service_account.github_actions[0].email : null
}

output "workload_identity_provider" {
  description = "Workload Identity Provider resource name"
  value       = var.enable_workload_identity_federation && var.github_repo_owner != "" ? google_iam_workload_identity_pool_provider.github[0].name : null
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}
