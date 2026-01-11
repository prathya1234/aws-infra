# Shared Variables for All Environments
# This file contains common variable definitions used across all environments

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "terraform-multiaccount-infra"
}

variable "organization" {
  description = "Organization name"
  type        = string
  default     = "your-org"
}

variable "region" {
  description = "Primary AWS region"
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "Secondary AWS region for multi-region setup"
  type        = string
  default     = "us-west-2"
}

# Account IDs for different environments
variable "account_ids" {
  description = "AWS Account IDs for different environments"
  type        = map(string)
  default = {
    tooling = "111111111111"  # Replace with your tooling account ID
    dev     = "222222222222"  # Replace with your dev account ID
    qa      = "333333333333"  # Replace with your qa account ID
    staging = "444444444444"  # Replace with your staging account ID
    prod    = "555555555555"  # Replace with your prod account ID
  }
}

# External ID for cross-account role assumption
variable "external_id" {
  description = "External ID for cross-account role assumption"
  type        = string
  sensitive   = true
  default     = "your-unique-external-id-change-this"
}

# Common tags applied to all resources
variable "common_tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Project     = "terraform-multiaccount-infra"
    ManagedBy   = "Terraform"
    Repository  = "terraform-multiaccount-infra"
  }
}

# VPC CIDR blocks for different environments
variable "vpc_cidrs" {
  description = "VPC CIDR blocks for different environments"
  type        = map(string)
  default = {
    dev     = "10.1.0.0/16"
    qa      = "10.2.0.0/16"
    staging = "10.3.0.0/16"
    prod    = "10.4.0.0/16"
  }
}

# Environment-specific configurations
variable "environment_configs" {
  description = "Environment-specific configurations"
  type = map(object({
    instance_types        = list(string)
    min_capacity         = number
    max_capacity         = number
    desired_capacity     = number
    enable_nat_gateway   = bool
    enable_vpc_endpoints = bool
    az_count            = number
    log_retention_days  = number
  }))
  default = {
    dev = {
      instance_types        = ["t3.micro", "t3.small"]
      min_capacity         = 1
      max_capacity         = 3
      desired_capacity     = 1
      enable_nat_gateway   = false
      enable_vpc_endpoints = false
      az_count            = 2
      log_retention_days  = 7
    }
    qa = {
      instance_types        = ["t3.small", "t3.medium"]
      min_capacity         = 1
      max_capacity         = 5
      desired_capacity     = 2
      enable_nat_gateway   = true
      enable_vpc_endpoints = true
      az_count            = 2
      log_retention_days  = 14
    }
    staging = {
      instance_types        = ["t3.medium", "t3.large"]
      min_capacity         = 2
      max_capacity         = 8
      desired_capacity     = 2
      enable_nat_gateway   = true
      enable_vpc_endpoints = true
      az_count            = 3
      log_retention_days  = 30
    }
    prod = {
      instance_types        = ["t3.large", "t3.xlarge"]
      min_capacity         = 3
      max_capacity         = 12
      desired_capacity     = 3
      enable_nat_gateway   = true
      enable_vpc_endpoints = true
      az_count            = 3
      log_retention_days  = 90
    }
  }
}