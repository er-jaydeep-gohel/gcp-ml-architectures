# Workload Identity Pool for GitHub Actions
resource "google_iam_workload_identity_pool" "github" {
  count = var.enable_workload_identity_federation ? 1 : 0

  provider = google-beta

  project                   = var.project_id
  workload_identity_pool_id = "${local.safe_base_name}-github-pool"
  display_name              = "GitHub Actions Pool"
  description               = "Workload Identity Pool for GitHub Actions"

  depends_on = [google_project_service.required_apis]
}

# Workload Identity Provider for GitHub
resource "google_iam_workload_identity_pool_provider" "github" {
  count = var.enable_workload_identity_federation && var.github_repo_owner != "" ? 1 : 0

  provider = google-beta

  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github[0].workload_identity_pool_id
  workload_identity_pool_provider_id = "${local.safe_base_name}-github-provider"
  display_name                       = "GitHub Actions Provider"
  description                        = "OIDC provider for GitHub Actions"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.actor"      = "assertion.actor"
    "attribute.repository" = "assertion.repository"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_condition = "assertion.repository == '${var.github_repo_owner}/${var.github_repo_name}'"
}

# Service Account for GitHub Actions
resource "google_service_account" "github_actions" {
  count = var.enable_workload_identity_federation ? 1 : 0

  account_id   = "${local.sa_deploy_name}-gh"
  display_name = "GitHub Actions Service Account"
  description  = "Service account for GitHub Actions workflows"
  project      = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Allow GitHub Actions to impersonate the service account
resource "google_service_account_iam_member" "github_actions_workload_identity" {
  count = var.enable_workload_identity_federation && var.github_repo_owner != "" ? 1 : 0

  service_account_id = google_service_account.github_actions[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github[0].name}/attribute.repository/${var.github_repo_owner}/${var.github_repo_name}"
}
