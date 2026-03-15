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

output "bucket_graph_data_name" {
  description = "Graph data bucket name"
  value       = google_storage_bucket.graph_data.name
}

output "bucket_models_name" {
  description = "Models bucket name"
  value       = google_storage_bucket.models.name
}

output "bq_graph_dataset" {
  description = "BigQuery graph dataset ID"
  value       = google_bigquery_dataset.graph.dataset_id
}

output "bq_nodes_table" {
  description = "BigQuery nodes table ID"
  value       = google_bigquery_table.nodes.table_id
}

output "bq_edges_table" {
  description = "BigQuery edges table ID"
  value       = google_bigquery_table.edges.table_id
}

output "bq_embeddings_table" {
  description = "BigQuery embeddings table ID"
  value       = google_bigquery_table.embeddings.table_id
}

output "bq_predictions_table" {
  description = "BigQuery predictions table ID"
  value       = google_bigquery_table.predictions.table_id
}

output "vertex_endpoint_name" {
  description = "Vertex AI Endpoint name"
  value       = google_vertex_ai_endpoint.gnn_endpoint.name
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
  description = "GNN monitoring dashboard URL"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.gnn.id}?project=${var.project_id}"
}

output "gpu_enabled" {
  description = "Whether GPU is enabled for training"
  value       = var.enable_gpu
}

output "gpu_type" {
  description = "GPU type for training"
  value       = var.gpu_type
}
