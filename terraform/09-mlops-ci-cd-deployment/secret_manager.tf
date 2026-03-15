# Secret for GitHub Token (for Cloud Build triggers)
resource "google_secret_manager_secret" "github_token" {
  count = var.enable_cloud_build_triggers && var.github_repo_name != "" ? 1 : 0

  secret_id = local.secret_github_token_name
  project   = var.project_id

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }

  labels = local.common_labels

  depends_on = [google_project_service.required_apis]
}

# Note: Secret version must be added manually or via separate process
# This is intentional to avoid storing secrets in Terraform state
