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

output "featurestore_id" {
  description = "Feature Store ID"
  value       = google_vertex_ai_featurestore.main.id
}

output "featurestore_name" {
  description = "Feature Store name"
  value       = google_vertex_ai_featurestore.main.name
}

output "entity_user_id" {
  description = "User entity type ID"
  value       = google_vertex_ai_featurestore_entitytype.user.id
}

output "entity_product_id" {
  description = "Product entity type ID"
  value       = google_vertex_ai_featurestore_entitytype.product.id
}

output "bucket_features_name" {
  description = "Features bucket name"
  value       = google_storage_bucket.features.name
}

output "bucket_dataflow_name" {
  description = "Dataflow temp/staging bucket name"
  value       = google_storage_bucket.dataflow.name
}

output "bq_dataset_features_id" {
  description = "Features BigQuery dataset ID"
  value       = google_bigquery_dataset.features.dataset_id
}

output "bq_table_user_features_id" {
  description = "User features table ID"
  value       = google_bigquery_table.user_features.table_id
}

output "bq_table_product_features_id" {
  description = "Product features table ID"
  value       = google_bigquery_table.product_features.table_id
}

output "pubsub_topic_events_name" {
  description = "Events Pub/Sub topic name"
  value       = google_pubsub_topic.events.name
}

output "pubsub_subscription_events_name" {
  description = "Events Pub/Sub subscription name"
  value       = google_pubsub_subscription.events.name
}

output "featurestore_service_account_email" {
  description = "Feature Store service account email"
  value       = google_service_account.featurestore.email
}

output "dataflow_service_account_email" {
  description = "Dataflow service account email"
  value       = google_service_account.dataflow.email
}

output "serving_service_account_email" {
  description = "Serving service account email"
  value       = google_service_account.serving.email
}

output "kms_key_id" {
  description = "KMS crypto key ID"
  value       = var.enable_cmek ? google_kms_crypto_key.key[0].id : null
}
