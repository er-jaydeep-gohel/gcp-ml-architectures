# GKE Cluster for Federated Learning Orchestration
resource "google_container_cluster" "federated_cluster" {
  name     = local.gke_cluster_name
  location = var.region
  project  = var.project_id

  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  network    = google_compute_network.vpc.name
  subnetwork = google_compute_subnetwork.subnet.name

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  # Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Remove default node pool
  remove_default_node_pool = true
  initial_node_count       = 1

  # Confidential Computing
  confidential_nodes {
    enabled = var.enable_confidential_computing
  }

  resource_labels = local.common_labels
}

# Node Pool for Aggregation (Confidential Computing)
resource "google_container_node_pool" "aggregation_pool" {
  name       = "aggregation-pool"
  location   = var.region
  cluster    = google_container_cluster.federated_cluster.name
  project    = var.project_id
  node_count = 1

  autoscaling {
    min_node_count = 1
    max_node_count = 3
  }

  node_config {
    machine_type = "n2d-standard-4"

    # Confidential Computing
    confidential_nodes {
      enabled = var.enable_confidential_computing
    }

    # Workload Identity
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    service_account = google_service_account.aggregation.email

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = local.common_labels

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}
