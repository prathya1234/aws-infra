# Development Environment Configuration
# This configuration deploys infrastructure to the DEV account

terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend config files
    # See backend-configs/dev.hcl
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_ids.dev}:role/${var.project_name}-cross-account-terraform-role"
    external_id  = var.external_id
    session_name = "terraform-dev-session"
  }

  default_tags {
    tags = merge(var.common_tags, {
      Environment = "dev"
      Account     = "dev"
    })
  }
}

# Local values for this environment
locals {
  environment = "dev"
  name_prefix = "${var.project_name}-${local.environment}"

  # Environment-specific configuration
  config = var.environment_configs[local.environment]

  # Common tags for this environment
  environment_tags = merge(var.common_tags, {
    Environment = local.environment
    Account     = "dev"
  })
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# KMS Module
module "kms" {
  source = "../../modules/kms"

  name_prefix             = local.name_prefix
  deletion_window_in_days = 7  # Shorter for dev environment
  enable_key_rotation     = false  # Disabled for dev to save costs
  common_tags            = local.environment_tags
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  name_prefix          = local.name_prefix
  region              = var.region
  vpc_cidr            = var.vpc_cidrs[local.environment]
  az_count            = local.config.az_count
  enable_nat_gateway  = local.config.enable_nat_gateway
  enable_vpc_endpoints = local.config.enable_vpc_endpoints
  common_tags         = local.environment_tags
}

# ALB Module
module "alb" {
  source = "../../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id               = module.vpc.vpc_id
  public_subnet_ids    = module.vpc.public_subnet_ids
  private_subnet_ids   = module.vpc.private_subnet_ids
  internal             = false
  allowed_cidr_blocks  = ["0.0.0.0/0"]  # Restrictive in production
  enable_deletion_protection = false   # Disabled for dev
  access_logs_enabled  = false         # Disabled for dev to save costs
  common_tags         = local.environment_tags
}

# CloudWatch Module
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name_prefix = local.name_prefix
  environment = local.environment
  region      = var.region
  kms_key_id  = module.kms.cloudwatch_kms_key_id

  log_groups = {
    application = {
      retention_in_days = local.config.log_retention_days
    }
    access = {
      retention_in_days = local.config.log_retention_days
    }
    error = {
      retention_in_days = local.config.log_retention_days
    }
  }

  create_alarm_topic = false  # Disabled for dev
  create_dashboard   = true

  # Basic metric alarms for dev
  metric_alarms = {
    high_cpu = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "CPUUtilization"
      namespace          = "AWS/ApplicationELB"
      period             = 300
      statistic          = "Average"
      threshold          = 80
      alarm_description  = "High CPU utilization on ALB"
      treat_missing_data = "notBreaching"
      dimensions = {
        LoadBalancer = module.alb.alb_arn
      }
    }
  }

  common_tags = local.environment_tags
}

# CloudTrail Module
module "cloudtrail" {
  source = "../../modules/cloudtrail"

  name_prefix                     = local.name_prefix
  kms_key_id                     = module.kms.s3_kms_key_id
  cloudwatch_kms_key_id          = module.kms.cloudwatch_kms_key_id
  include_global_service_events   = true
  is_multi_region_trail          = false  # Single region for dev
  enable_log_file_validation     = false  # Disabled for dev
  enable_lifecycle               = true
  log_retention_days             = 30     # Shorter retention for dev
  cloudwatch_log_retention_days  = local.config.log_retention_days
  force_destroy                  = true   # Allow destruction for dev
  common_tags                    = local.environment_tags
}