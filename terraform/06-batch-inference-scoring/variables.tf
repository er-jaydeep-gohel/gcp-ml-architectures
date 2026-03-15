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
  default     = "batch-inference"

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
  default     = "10.6.0.0/24"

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
  description = "Enable private IP for batch prediction jobs"
  type        = bool
  default     = true
}

variable "batch_machine_type" {
  description = "Machine type for batch prediction workers"
  type        = string
  default     = "n1-standard-4"
}

variable "max_replica_count" {
  description = "Maximum number of worker replicas for batch prediction"
  type        = number
  default     = 10

  validation {
    condition     = var.max_replica_count >= 1 && var.max_replica_count <= 100
    error_message = "Max replica count must be between 1 and 100."
  }
}

variable "batch_timeout_hours" {
  description = "Timeout for batch prediction jobs in hours"
  type        = number
  default     = 24

  validation {
    condition     = var.batch_timeout_hours > 0 && var.batch_timeout_hours <= 168
    error_message = "Batch timeout must be between 1 and 168 hours (7 days)."
  }
}

variable "scheduler_cron" {
  description = "Cron schedule for batch jobs (default: daily at 2 AM UTC)"
  type        = string
  default     = "0 2 * * *"
}

variable "scheduler_timezone" {
  description = "Timezone for Cloud Scheduler"
  type        = string
  default     = "UTC"
}

variable "enable_error_notifications" {
  description = "Enable error notifications via Pub/Sub"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
