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
  default     = "featurestore"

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
  default     = "10.1.0.0/24"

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
  description = "Enable private IP for Dataflow workers"
  type        = bool
  default     = true
}

variable "online_store_node_count" {
  description = "Number of nodes for Feature Store online serving"
  type        = number
  default     = 1

  validation {
    condition     = var.online_store_node_count >= 1 && var.online_store_node_count <= 50
    error_message = "Node count must be between 1 and 50."
  }
}

variable "online_store_enable_autoscaling" {
  description = "Enable autoscaling for online store"
  type        = bool
  default     = true
}

variable "online_store_min_nodes" {
  description = "Minimum nodes for autoscaling"
  type        = number
  default     = 1

  validation {
    condition     = var.online_store_min_nodes >= 1
    error_message = "Min nodes must be at least 1."
  }
}

variable "online_store_max_nodes" {
  description = "Maximum nodes for autoscaling"
  type        = number
  default     = 5

  validation {
    condition     = var.online_store_max_nodes >= 1 && var.online_store_max_nodes <= 50
    error_message = "Max nodes must be between 1 and 50."
  }
}

variable "online_store_cpu_utilization_target" {
  description = "Target CPU utilization for autoscaling (0-100)"
  type        = number
  default     = 70

  validation {
    condition     = var.online_store_cpu_utilization_target > 0 && var.online_store_cpu_utilization_target <= 100
    error_message = "CPU target must be between 1 and 100."
  }
}

variable "dataflow_max_workers" {
  description = "Maximum number of Dataflow workers"
  type        = number
  default     = 10

  validation {
    condition     = var.dataflow_max_workers >= 1 && var.dataflow_max_workers <= 1000
    error_message = "Max workers must be between 1 and 1000."
  }
}

variable "dataflow_machine_type" {
  description = "Machine type for Dataflow workers"
  type        = string
  default     = "n1-standard-4"
}

variable "feature_ttl_days" {
  description = "Time-to-live for feature values in days"
  type        = number
  default     = 90

  validation {
    condition     = var.feature_ttl_days >= 1
    error_message = "TTL must be at least 1 day."
  }
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
