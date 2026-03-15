variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be 6-30 characters, lowercase letters, digits, hyphens. Must start with letter."
  }
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "mlops"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,20}$", var.project_name))
    error_message = "Project name must be 2-20 characters, lowercase alphanumeric and hyphens only."
  }
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "cloud" {
  description = "Cloud provider (gcp, aws, azure)"
  type        = string
  default     = "gcp"

  validation {
    condition     = contains(["gcp", "aws", "azure"], var.cloud)
    error_message = "Cloud must be gcp, aws, or azure."
  }
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "training"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,20}$", var.app_name))
    error_message = "App name must be 2-20 characters, lowercase alphanumeric and hyphens only."
  }
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region format (e.g., us-central1)."
  }
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]-[a-z]$", var.zone))
    error_message = "Zone must be a valid GCP zone format (e.g., us-central1-a)."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for VPC subnet"
  type        = string
  default     = "10.2.0.0/24"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "enable_cmek" {
  description = "Enable Customer Managed Encryption Keys"
  type        = bool
  default     = true
}

variable "enable_private_ip" {
  description = "Enable private IP for training jobs"
  type        = bool
  default     = true
}

variable "training_machine_type" {
  description = "Machine type for training jobs"
  type        = string
  default     = "n1-standard-4"
}

variable "training_accelerator_type" {
  description = "Accelerator type for training (e.g., NVIDIA_TESLA_T4)"
  type        = string
  default     = ""
}

variable "training_accelerator_count" {
  description = "Number of accelerators for training"
  type        = number
  default     = 0

  validation {
    condition     = var.training_accelerator_count >= 0 && var.training_accelerator_count <= 8
    error_message = "Accelerator count must be between 0 and 8."
  }
}

variable "use_spot_instances" {
  description = "Use Spot/Preemptible VMs for training"
  type        = bool
  default     = false
}

variable "enable_pipeline_caching" {
  description = "Enable caching for pipeline steps"
  type        = bool
  default     = true
}

variable "github_repo_owner" {
  description = "GitHub repository owner for Cloud Build trigger"
  type        = string
  default     = ""
}

variable "github_repo_name" {
  description = "GitHub repository name for Cloud Build trigger"
  type        = string
  default     = ""
}

variable "github_branch" {
  description = "GitHub branch for Cloud Build trigger"
  type        = string
  default     = "main"
}

variable "enable_cloudbuild_trigger" {
  description = "Enable Cloud Build trigger for CI/CD"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
