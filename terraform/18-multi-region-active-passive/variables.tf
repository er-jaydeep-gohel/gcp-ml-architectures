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
  default     = "prod"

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
  default     = "multi-region"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,20}$", var.app_name))
    error_message = "App name must be 2-20 characters, lowercase alphanumeric and hyphens only."
  }
}

variable "primary_region" {
  description = "Primary GCP region"
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.primary_region))
    error_message = "Region must be a valid GCP region format (e.g., us-central1)."
  }
}

variable "secondary_region" {
  description = "Secondary GCP region for failover"
  type        = string
  default     = "us-east1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.secondary_region))
    error_message = "Region must be a valid GCP region format (e.g., us-east1)."
  }
}

variable "enable_cmek" {
  description = "Enable Customer Managed Encryption Keys"
  type        = bool
  default     = true
}

variable "primary_min_replicas" {
  description = "Minimum replicas in primary region"
  type        = number
  default     = 1

  validation {
    condition     = var.primary_min_replicas >= 1 && var.primary_min_replicas <= 100
    error_message = "Primary min replicas must be between 1 and 100."
  }
}

variable "primary_max_replicas" {
  description = "Maximum replicas in primary region"
  type        = number
  default     = 10

  validation {
    condition     = var.primary_max_replicas >= 1 && var.primary_max_replicas <= 100
    error_message = "Primary max replicas must be between 1 and 100."
  }
}

variable "secondary_min_replicas" {
  description = "Minimum replicas in secondary region (standby)"
  type        = number
  default     = 1

  validation {
    condition     = var.secondary_min_replicas >= 1 && var.secondary_min_replicas <= 100
    error_message = "Secondary min replicas must be between 1 and 100."
  }
}

variable "secondary_max_replicas" {
  description = "Maximum replicas in secondary region"
  type        = number
  default     = 10

  validation {
    condition     = var.secondary_max_replicas >= 1 && var.secondary_max_replicas <= 100
    error_message = "Secondary max replicas must be between 1 and 100."
  }
}

variable "health_check_interval_sec" {
  description = "Health check interval in seconds"
  type        = number
  default     = 10

  validation {
    condition     = var.health_check_interval_sec >= 5 && var.health_check_interval_sec <= 300
    error_message = "Health check interval must be between 5 and 300 seconds."
  }
}

variable "alert_email" {
  description = "Email address for failover alerts"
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
