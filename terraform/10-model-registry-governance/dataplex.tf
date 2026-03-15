# Dataplex Lake for Data Governance
resource "google_dataplex_lake" "governance" {
  count    = var.enable_dataplex_governance ? 1 : 0
  name     = local.dataplex_lake_name
  location = var.region
  project  = var.project_id

  labels = local.common_labels
}

# Dataplex Zone for Training Data
resource "google_dataplex_zone" "training_data" {
  count    = var.enable_dataplex_governance ? 1 : 0
  name     = local.dataplex_zone_name
  location = var.region
  lake     = google_dataplex_lake.governance[0].name
  project  = var.project_id

  type = "RAW"

  resource_spec {
    location_type = "SINGLE_REGION"
  }

  discovery_spec {
    enabled = true
  }

  labels = local.common_labels
}
