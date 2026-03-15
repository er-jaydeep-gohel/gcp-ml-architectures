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
  default     = "drift-detection"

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

variable "enable_cmek" {
  description = "Enable Customer Managed Encryption Keys"
  type        = bool
  default     = true
}

variable "drift_threshold" {
  description = "Jensen-Shannon divergence threshold for drift detection"
  type        = number
  default     = 0.1

  validation {
    condition     = var.drift_threshold >= 0 && var.drift_threshold <= 1
    error_message = "Drift threshold must be between 0 and 1."
  }
}

variable "sampling_rate" {
  description = "Percentage of predictions to log (0-100)"
  type        = number
  default     = 10

  validation {
    condition     = var.sampling_rate >= 0 && var.sampling_rate <= 100
    error_message = "Sampling rate must be between 0 and 100."
  }
}

variable "monitoring_frequency_hours" {
  description = "How often to run drift detection (in hours)"
  type        = number
  default     = 1

  validation {
    condition     = var.monitoring_frequency_hours > 0 && var.monitoring_frequency_hours <= 24
    error_message = "Monitoring frequency must be between 1 and 24 hours."
  }
}

variable "alert_email" {
  description = "Email address for drift alerts"
  type        = string
  default     = "ml-alerts@example.com"

  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.alert_email))
    error_message = "Must be a valid email address."
  }
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
