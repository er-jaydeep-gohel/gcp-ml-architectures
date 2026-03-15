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
  default     = "edge-ml"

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
  default     = "10.8.0.0/24"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "enable_private_ip" {
  description = "Enable private IP for resources"
  type        = bool
  default     = true
}

variable "enable_cmek" {
  description = "Enable Customer Managed Encryption Keys"
  type        = bool
  default     = true
}

variable "model_quantization" {
  description = "Model quantization type (int8, float16, none)"
  type        = string
  default     = "int8"

  validation {
    condition     = contains(["int8", "float16", "none"], var.model_quantization)
    error_message = "Model quantization must be int8, float16, or none."
  }
}

variable "enable_edge_tpu" {
  description = "Enable Edge TPU compilation"
  type        = bool
  default     = true
}

variable "canary_percentage" {
  description = "Percentage of devices for canary deployment"
  type        = number
  default     = 1

  validation {
    condition     = var.canary_percentage >= 0 && var.canary_percentage <= 100
    error_message = "Canary percentage must be between 0 and 100."
  }
}

variable "sync_interval_minutes" {
  description = "Device sync interval in minutes"
  type        = number
  default     = 5

  validation {
    condition     = var.sync_interval_minutes > 0 && var.sync_interval_minutes <= 1440
    error_message = "Sync interval must be between 1 and 1440 minutes (24 hours)."
  }
}

variable "log_buffer_size_mb" {
  description = "Edge device log buffer size in MB"
  type        = number
  default     = 100

  validation {
    condition     = var.log_buffer_size_mb > 0 && var.log_buffer_size_mb <= 10000
    error_message = "Log buffer size must be between 1 and 10000 MB."
  }
}

variable "enable_model_signing" {
  description = "Enable cryptographic model signing"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
