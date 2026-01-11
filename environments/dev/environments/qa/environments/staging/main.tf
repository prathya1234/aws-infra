# Staging Environment Configuration
# This configuration deploys infrastructure to the STAGING account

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
    # See backend-configs/staging.hcl
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_ids.staging}:role/${var.project_name}-cross-account-terraform-role"
    external_id  = var.external_id
    session_name = "terraform-staging-session"
  }

  default_tags {
    tags = merge(var.common_tags, {
      Environment = "staging"
      Account     = "staging"
    })
  }
}

# Secondary region provider for multi-region setup
provider "aws" {
  alias  = "secondary"
  region = var.secondary_region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_ids.staging}:role/${var.project_name}-cross-account-terraform-role"
    external_id  = var.external_id
    session_name = "terraform-staging-secondary-session"
  }

  default_tags {
    tags = merge(var.common_tags, {
      Environment = "staging"
      Account     = "staging"
      Region      = "secondary"
    })
  }
}

# Local values for this environment
locals {
  environment = "staging"
  name_prefix = "${var.project_name}-${local.environment}"

  # Environment-specific configuration
  config = var.environment_configs[local.environment]

  # Common tags for this environment
  environment_tags = merge(var.common_tags, {
    Environment = local.environment
    Account     = "staging"
  })
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# KMS Module - Primary Region
module "kms" {
  source = "../../modules/kms"

  name_prefix             = local.name_prefix
  deletion_window_in_days = 14
  enable_key_rotation     = true
  common_tags            = local.environment_tags
}

# VPC Module - Primary Region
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

# ALB Module - Primary Region
module "alb" {
  source = "../../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id               = module.vpc.vpc_id
  public_subnet_ids    = module.vpc.public_subnet_ids
  private_subnet_ids   = module.vpc.private_subnet_ids
  internal             = false
  allowed_cidr_blocks  = ["10.0.0.0/8", "172.16.0.0/12"]
  enable_deletion_protection = true
  access_logs_enabled  = true
  access_logs_bucket   = aws_s3_bucket.alb_logs.bucket
  common_tags         = local.environment_tags
}

# Random ID for unique bucket names
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# S3 bucket for ALB access logs
resource "aws_s3_bucket" "alb_logs" {
  bucket        = "${local.name_prefix}-alb-logs-${random_id.bucket_suffix.hex}"
  force_destroy = false

  tags = merge(local.environment_tags, {
    Name = "${local.name_prefix}-alb-logs"
  })
}

resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = module.kms.s3_kms_key_id
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  rule {
    id     = "alb_logs_lifecycle"
    status = "Enabled"

    expiration {
      days = 180
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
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
    performance = {
      retention_in_days = local.config.log_retention_days
    }
    security = {
      retention_in_days = 90
    }
  }

  create_alarm_topic = true
  alarm_email       = "staging-alerts@yourcompany.com"
  create_dashboard   = true

  # Comprehensive metric alarms for staging
  metric_alarms = {
    high_cpu = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "CPUUtilization"
      namespace          = "AWS/ApplicationELB"
      period             = 300
      statistic          = "Average"
      threshold          = 70
      alarm_description  = "High CPU utilization on ALB"
      treat_missing_data = "notBreaching"
      dimensions = {
        LoadBalancer = module.alb.alb_arn
      }
    }
    high_response_time = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 3
      metric_name        = "TargetResponseTime"
      namespace          = "AWS/ApplicationELB"
      period             = 300
      statistic          = "Average"
      threshold          = 0.5
      alarm_description  = "High response time on ALB"
      treat_missing_data = "notBreaching"
      dimensions = {
        LoadBalancer = module.alb.alb_arn
      }
    }
    http_5xx_errors = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "HTTPCode_ELB_5XX_Count"
      namespace          = "AWS/ApplicationELB"
      period             = 300
      statistic          = "Sum"
      threshold          = 10
      alarm_description  = "High 5XX error rate on ALB"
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
  is_multi_region_trail          = true
  enable_log_file_validation     = true
  enable_lifecycle               = true
  log_retention_days             = 365
  cloudwatch_log_retention_days  = local.config.log_retention_days
  force_destroy                  = false
  common_tags                    = local.environment_tags
}