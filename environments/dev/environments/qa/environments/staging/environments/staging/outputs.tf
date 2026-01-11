# Staging Environment Outputs

output "account_id" {
  description = "AWS Account ID for staging environment"
  value       = data.aws_caller_identity.current.account_id
}

output "region" {
  description = "AWS Region for staging environment"
  value       = data.aws_region.current.name
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.alb.alb_zone_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb.alb_arn
}

output "kms_main_key_arn" {
  description = "ARN of the main KMS key"
  value       = module.kms.main_kms_key_arn
}

output "kms_s3_key_arn" {
  description = "ARN of the S3 KMS key"
  value       = module.kms.s3_kms_key_arn
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail"
  value       = module.cloudtrail.cloudtrail_arn
}

output "cloudtrail_bucket_name" {
  description = "Name of the CloudTrail S3 bucket"
  value       = module.cloudtrail.s3_bucket_id
}

output "cloudwatch_log_groups" {
  description = "CloudWatch log group names"
  value       = module.cloudwatch.log_group_names
}

output "cloudwatch_dashboard_url" {
  description = "URL of the CloudWatch dashboard"
  value       = module.cloudwatch.dashboard_url
}

output "cloudwatch_alarm_topic_arn" {
  description = "ARN of the CloudWatch alarm SNS topic"
  value       = module.cloudwatch.alarm_topic_arn
}