output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bucket_metadata_name" {
  description = "Metadata bucket name"
  value       = google_storage_bucket.metadata.name
}

output "bucket_artifacts_name" {
  description = "Artifacts bucket name"
  value       = google_storage_bucket.artifacts.name
}

output "bq_registry_dataset" {
  description = "BigQuery registry dataset ID"
  value       = google_bigquery_dataset.registry.dataset_id
}

output "bq_models_table" {
  description = "BigQuery models table ID"
  value       = google_bigquery_table.models.table_id
}

output "bq_versions_table" {
  description = "BigQuery model versions table ID"
  value       = google_bigquery_table.model_versions.table_id
}

output "bq_deployments_table" {
  description = "BigQuery deployments table ID"
  value       = google_bigquery_table.deployments.table_id
}

output "bq_lineage_table" {
  description = "BigQuery lineage table ID"
  value       = google_bigquery_table.lineage.table_id
}

output "pubsub_model_events_topic" {
  description = "Model events Pub/Sub topic name"
  value       = google_pubsub_topic.model_events.name
}

output "pubsub_approval_topic" {
  description = "Approval Pub/Sub topic name"
  value       = google_pubsub_topic.approval.name
}

output "dataplex_lake_name" {
  description = "Dataplex lake name"
  value       = var.enable_dataplex_governance ? google_dataplex_lake.governance[0].name : null
}

output "registry_service_account_email" {
  description = "Registry service account email"
  value       = google_service_account.registry.email
}

output "deployment_service_account_email" {
  description = "Deployment service account email"
  value       = google_service_account.deployment.email
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dashboard_url" {
  description = "Monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.registry.id}?project=${var.project_id}"
}

output "vpc_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "vpc_connector_id" {
  description = "VPC Connector ID"
  value       = google_vpc_access_connector.connector.id
}
