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
  default     = "federated-ml"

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

variable "enable_confidential_computing" {
  description = "Enable Confidential Computing for secure aggregation"
  type        = bool
  default     = true
}

variable "differential_privacy_epsilon" {
  description = "Differential privacy epsilon (privacy budget)"
  type        = number
  default     = 1.0

  validation {
    condition     = var.differential_privacy_epsilon > 0 && var.differential_privacy_epsilon <= 10
    error_message = "Epsilon must be between 0 and 10."
  }
}

variable "device_selection_percent" {
  description = "Percentage of devices to select per round (0-100)"
  type        = number
  default     = 0.01

  validation {
    condition     = var.device_selection_percent > 0 && var.device_selection_percent <= 100
    error_message = "Device selection percent must be between 0 and 100."
  }
}

variable "training_rounds" {
  description = "Number of federated training rounds"
  type        = number
  default     = 100

  validation {
    condition     = var.training_rounds > 0
    error_message = "Training rounds must be positive."
  }
}

variable "alert_email" {
  description = "Email address for training alerts"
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
