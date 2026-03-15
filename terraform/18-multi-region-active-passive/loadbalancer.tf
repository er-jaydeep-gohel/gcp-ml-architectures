# Health Check for Vertex AI Endpoints
resource "google_compute_health_check" "vertex_health" {
  name    = "${local.safe_base_name}-health-check"
  project = var.project_id

  timeout_sec         = 5
  check_interval_sec  = var.health_check_interval_sec
  healthy_threshold   = 2
  unhealthy_threshold = 3

  https_health_check {
    port         = 443
    request_path = "/v1/health" # Vertex AI health endpoint
  }
}

# Backend Service for Primary Region
resource "google_compute_backend_service" "ml_backend" {
  name        = local.lb_backend_service_name
  project     = var.project_id
  protocol    = "HTTPS"
  timeout_sec = 30

  health_checks = [google_compute_health_check.vertex_health.id]

  # Primary region backend
  backend {
    group = google_compute_network_endpoint_group.primary_neg.id
  }

  # Secondary region backend (standby)
  backend {
    group = google_compute_network_endpoint_group.secondary_neg.id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}

# Network Endpoint Group - Primary
resource "google_compute_network_endpoint_group" "primary_neg" {
  name    = "${local.safe_base_name}-${local.primary_region_short}-neg"
  project = var.project_id
  network = google_compute_network.vpc_primary.id
  zone    = "${var.primary_region}-a"

  network_endpoint_type = "INTERNET_FQDN_PORT"
}

# Network Endpoint Group - Secondary
resource "google_compute_network_endpoint_group" "secondary_neg" {
  name    = "${local.safe_base_name}-${local.secondary_region_short}-neg"
  project = var.project_id
  network = google_compute_network.vpc_secondary.id
  zone    = "${var.secondary_region}-a"

  network_endpoint_type = "INTERNET_FQDN_PORT"
}

# URL Map
resource "google_compute_url_map" "ml_url_map" {
  name            = local.lb_url_map_name
  project         = var.project_id
  default_service = google_compute_backend_service.ml_backend.id
}

# Target HTTPS Proxy
resource "google_compute_target_https_proxy" "ml_proxy" {
  name    = local.lb_target_proxy_name
  project = var.project_id
  url_map = google_compute_url_map.ml_url_map.id

  # Note: SSL certificate must be created separately
  # ssl_certificates = [google_compute_ssl_certificate.ml_cert.id]
}

# Global Forwarding Rule
resource "google_compute_global_forwarding_rule" "ml_forwarding_rule" {
  name        = local.lb_forwarding_rule_name
  project     = var.project_id
  target      = google_compute_target_https_proxy.ml_proxy.id
  port_range  = "443"
  ip_protocol = "TCP"

  labels = local.common_labels
}

# Reserve Global IP Address
resource "google_compute_global_address" "ml_lb_ip" {
  name    = "${local.safe_base_name}-lb-ip"
  project = var.project_id
}
