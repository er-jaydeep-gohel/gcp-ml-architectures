# Dataplex Lake
resource "google_dataplex_lake" "lake" {
  count = var.enable_dataplex ? 1 : 0

  name     = local.dataplex_lake_name
  location = var.region
  project  = var.project_id

  description = "Data Lakehouse for ML workloads"

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}

# Raw Zone
resource "google_dataplex_zone" "raw" {
  count = var.enable_dataplex ? 1 : 0

  name     = local.dataplex_zone_raw_name
  location = var.region
  lake     = google_dataplex_lake.lake[0].name
  project  = var.project_id

  type = "RAW"

  description = "Raw data landing zone"

  discovery_spec {
    enabled  = true
    schedule = "0 */12 * * *" # Every 12 hours
  }

  resource_spec {
    location_type = "SINGLE_REGION"
  }

  labels = local.common_labels
}

# Curated Zone
resource "google_dataplex_zone" "curated" {
  count = var.enable_dataplex ? 1 : 0

  name     = local.dataplex_zone_curated_name
  location = var.region
  lake     = google_dataplex_lake.lake[0].name
  project  = var.project_id

  type = "CURATED"

  description = "Curated data for ML and analytics"

  discovery_spec {
    enabled  = true
    schedule = "0 */6 * * *" # Every 6 hours
  }

  resource_spec {
    location_type = "SINGLE_REGION"
  }

  labels = local.common_labels
}

# Raw GCS Asset
resource "google_dataplex_asset" "raw_gcs" {
  count = var.enable_dataplex ? 1 : 0

  name          = "${local.dataplex_zone_raw_name}-gcs"
  location      = var.region
  lake          = google_dataplex_lake.lake[0].name
  dataplex_zone = google_dataplex_zone.raw[0].name
  project       = var.project_id

  description = "Raw GCS bucket asset"

  discovery_spec {
    enabled  = true
    schedule = "0 */12 * * *"
  }

  resource_spec {
    name = "projects/${var.project_id}/buckets/${google_storage_bucket.raw.name}"
    type = "STORAGE_BUCKET"
  }

  labels = local.common_labels
}

# Raw BigQuery Asset
resource "google_dataplex_asset" "raw_bq" {
  count = var.enable_dataplex ? 1 : 0

  name          = "${local.dataplex_zone_raw_name}-bq"
  location      = var.region
  lake          = google_dataplex_lake.lake[0].name
  dataplex_zone = google_dataplex_zone.raw[0].name
  project       = var.project_id

  description = "Raw BigQuery dataset asset"

  discovery_spec {
    enabled  = true
    schedule = "0 */12 * * *"
  }

  resource_spec {
    name = "projects/${var.project_id}/datasets/${google_bigquery_dataset.raw.dataset_id}"
    type = "BIGQUERY_DATASET"
  }

  labels = local.common_labels
}

# Curated GCS Asset
resource "google_dataplex_asset" "curated_gcs" {
  count = var.enable_dataplex ? 1 : 0

  name          = "${local.dataplex_zone_curated_name}-gcs"
  location      = var.region
  lake          = google_dataplex_lake.lake[0].name
  dataplex_zone = google_dataplex_zone.curated[0].name
  project       = var.project_id

  description = "Curated GCS bucket asset"

  discovery_spec {
    enabled  = true
    schedule = "0 */6 * * *"
  }

  resource_spec {
    name = "projects/${var.project_id}/buckets/${google_storage_bucket.curated.name}"
    type = "STORAGE_BUCKET"
  }

  labels = local.common_labels
}

# Curated BigQuery Asset
resource "google_dataplex_asset" "curated_bq" {
  count = var.enable_dataplex ? 1 : 0

  name          = "${local.dataplex_zone_curated_name}-bq"
  location      = var.region
  lake          = google_dataplex_lake.lake[0].name
  dataplex_zone = google_dataplex_zone.curated[0].name
  project       = var.project_id

  description = "Curated BigQuery dataset asset"

  discovery_spec {
    enabled  = true
    schedule = "0 */6 * * *"
  }

  resource_spec {
    name = "projects/${var.project_id}/datasets/${google_bigquery_dataset.curated.dataset_id}"
    type = "BIGQUERY_DATASET"
  }

  labels = local.common_labels
}
