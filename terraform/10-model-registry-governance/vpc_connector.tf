# Serverless VPC Access Connector
resource "google_vpc_access_connector" "connector" {
  name          = substr("${local.safe_base_name}-conn", 0, 25)
  region        = var.region
  project       = var.project_id
  network       = google_compute_network.vpc.name
  ip_cidr_range = "10.8.0.0/28" # Reserved range for connector, must not overlap with VPC

  min_instances = 2
  max_instances = 3
}
