# PRIMARY REGION VPC
resource "google_compute_network" "vpc_primary" {
  name                    = local.vpc_primary_name
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_primary" {
  name          = local.subnet_primary_name
  project       = var.project_id
  region        = var.primary_region
  network       = google_compute_network.vpc_primary.id
  ip_cidr_range = "10.0.0.0/20"

  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

# PRIMARY REGION PSA
resource "google_compute_global_address" "private_ip_alloc_primary" {
  name          = "${local.safe_base_name}-${local.primary_region_short}-psa"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc_primary.id
}

resource "google_service_networking_connection" "private_service_connection_primary" {
  network                 = google_compute_network.vpc_primary.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_alloc_primary.name]
}

# SECONDARY REGION VPC
resource "google_compute_network" "vpc_secondary" {
  name                    = local.vpc_secondary_name
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_secondary" {
  name          = local.subnet_secondary_name
  project       = var.project_id
  region        = var.secondary_region
  network       = google_compute_network.vpc_secondary.id
  ip_cidr_range = "10.1.0.0/20"

  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

# SECONDARY REGION PSA
resource "google_compute_global_address" "private_ip_alloc_secondary" {
  name          = "${local.safe_base_name}-${local.secondary_region_short}-psa"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc_secondary.id
}

resource "google_service_networking_connection" "private_service_connection_secondary" {
  network                 = google_compute_network.vpc_secondary.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_alloc_secondary.name]
}

# Firewall Rules - Primary
resource "google_compute_firewall" "allow_internal_primary" {
  name    = "${local.safe_base_name}-${local.primary_region_short}-allow-internal"
  project = var.project_id
  network = google_compute_network.vpc_primary.name

  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "udp"
  }
  allow {
    protocol = "icmp"
  }

  source_ranges = ["10.0.0.0/8"]
}

resource "google_compute_firewall" "allow_health_check_primary" {
  name    = "${local.safe_base_name}-${local.primary_region_short}-allow-health"
  project = var.project_id
  network = google_compute_network.vpc_primary.name

  allow {
    protocol = "tcp"
  }

  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"] # GCP health check ranges
}

# Firewall Rules - Secondary
resource "google_compute_firewall" "allow_internal_secondary" {
  name    = "${local.safe_base_name}-${local.secondary_region_short}-allow-internal"
  project = var.project_id
  network = google_compute_network.vpc_secondary.name

  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "udp"
  }
  allow {
    protocol = "icmp"
  }

  source_ranges = ["10.0.0.0/8"]
}

resource "google_compute_firewall" "allow_health_check_secondary" {
  name    = "${local.safe_base_name}-${local.secondary_region_short}-allow-health"
  project = var.project_id
  network = google_compute_network.vpc_secondary.name

  allow {
    protocol = "tcp"
  }

  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"] # GCP health check ranges
}
