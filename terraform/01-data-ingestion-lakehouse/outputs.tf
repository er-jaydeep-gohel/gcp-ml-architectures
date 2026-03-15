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

output "bucket_raw_name" {
  description = "Raw data bucket name"
  value       = google_storage_bucket.raw.name
}

output "bucket_processed_name" {
  description = "Processed data bucket name"
  value       = google_storage_bucket.processed.name
}

output "bucket_curated_name" {
  description = "Curated data bucket name"
  value       = google_storage_bucket.curated.name
}

output "bucket_dlq_name" {
  description = "Dead letter queue bucket name"
  value       = google_storage_bucket.dlq.name
}

output "bucket_dataflow_name" {
  description = "Dataflow temp/staging bucket name"
  value       = google_storage_bucket.dataflow.name
}

output "bq_dataset_raw_id" {
  description = "Raw BigQuery dataset ID"
  value       = google_bigquery_dataset.raw.dataset_id
}

output "bq_dataset_curated_id" {
  description = "Curated BigQuery dataset ID"
  value       = google_bigquery_dataset.curated.dataset_id
}

output "bq_table_events_id" {
  description = "Events table ID"
  value       = google_bigquery_table.events.table_id
}

output "bq_table_transactions_id" {
  description = "Transactions table ID"
  value       = google_bigquery_table.transactions.table_id
}

output "pubsub_topic_events_name" {
  description = "Events Pub/Sub topic name"
  value       = google_pubsub_topic.events.name
}

output "pubsub_subscription_events_name" {
  description = "Events Pub/Sub subscription name"
  value       = google_pubsub_subscription.events.name
}

output "pubsub_topic_dlq_name" {
  description = "DLQ Pub/Sub topic name"
  value       = google_pubsub_topic.dlq.name
}

output "dataflow_service_account_email" {
  description = "Dataflow service account email"
  value       = google_service_account.dataflow.email
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}

output "dataplex_lake_name" {
  description = "Dataplex lake name"
  value       = var.enable_dataplex ? google_dataplex_lake.lake[0].name : null
}

output "dataplex_zone_raw_name" {
  description = "Dataplex raw zone name"
  value       = var.enable_dataplex ? google_dataplex_zone.raw[0].name : null
}

output "dataplex_zone_curated_name" {
  description = "Dataplex curated zone name"
  value       = var.enable_dataplex ? google_dataplex_zone.curated[0].name : null
}
