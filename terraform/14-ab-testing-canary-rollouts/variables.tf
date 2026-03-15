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
  default     = "ab-testing"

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

variable "canary_traffic_percent" {
  description = "Initial canary traffic percentage (0-100)"
  type        = number
  default     = 1

  validation {
    condition     = var.canary_traffic_percent >= 0 && var.canary_traffic_percent <= 100
    error_message = "Canary traffic percent must be between 0 and 100."
  }
}

variable "error_rate_threshold" {
  description = "Maximum allowed error rate (0-1)"
  type        = number
  default     = 0.01

  validation {
    condition     = var.error_rate_threshold >= 0 && var.error_rate_threshold <= 1
    error_message = "Error rate threshold must be between 0 and 1."
  }
}

variable "latency_threshold_ms" {
  description = "Maximum allowed p99 latency in milliseconds"
  type        = number
  default     = 100

  validation {
    condition     = var.latency_threshold_ms > 0
    error_message = "Latency threshold must be positive."
  }
}

variable "alert_email" {
  description = "Email address for rollback alerts"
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
