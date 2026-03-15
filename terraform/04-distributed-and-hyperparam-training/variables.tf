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
  default     = "distributed"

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
  default     = "10.3.0.0/24"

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

variable "master_machine_type" {
  description = "Machine type for master node"
  type        = string
  default     = "a2-highgpu-1g"
}

variable "master_accelerator_type" {
  description = "Accelerator type for master node"
  type        = string
  default     = "NVIDIA_TESLA_A100"
}

variable "master_accelerator_count" {
  description = "Number of accelerators for master node"
  type        = number
  default     = 1

  validation {
    condition     = var.master_accelerator_count >= 0 && var.master_accelerator_count <= 16
    error_message = "Accelerator count must be between 0 and 16."
  }
}

variable "worker_machine_type" {
  description = "Machine type for worker nodes"
  type        = string
  default     = "a2-highgpu-1g"
}

variable "worker_accelerator_type" {
  description = "Accelerator type for worker nodes"
  type        = string
  default     = "NVIDIA_TESLA_A100"
}

variable "worker_accelerator_count" {
  description = "Number of accelerators per worker node"
  type        = number
  default     = 1

  validation {
    condition     = var.worker_accelerator_count >= 0 && var.worker_accelerator_count <= 16
    error_message = "Accelerator count must be between 0 and 16."
  }
}

variable "worker_replica_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2

  validation {
    condition     = var.worker_replica_count >= 0 && var.worker_replica_count <= 100
    error_message = "Worker replica count must be between 0 and 100."
  }
}

variable "use_spot_instances" {
  description = "Use Spot/Preemptible VMs for training"
  type        = bool
  default     = false
}

variable "enable_reduction_server" {
  description = "Enable reduction server for gradient aggregation"
  type        = bool
  default     = true
}

variable "checkpoint_frequency_steps" {
  description = "Save checkpoint every N steps"
  type        = number
  default     = 100

  validation {
    condition     = var.checkpoint_frequency_steps > 0
    error_message = "Checkpoint frequency must be positive."
  }
}

variable "enable_tensorboard" {
  description = "Enable Vertex AI TensorBoard"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
