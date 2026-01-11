# CloudTrail Module Outputs

output "cloudtrail_id" {
  description = "Name of the CloudTrail"
  value       = aws_cloudtrail.main.id
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail"
  value       = aws_cloudtrail.main.arn
}

output "cloudtrail_home_region" {
  description = "Region in which the CloudTrail was created"
  value       = aws_cloudtrail.main.home_region
}

output "s3_bucket_id" {
  description = "Name of the S3 bucket for CloudTrail logs"
  value       = aws_s3_bucket.cloudtrail_logs.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket for CloudTrail logs"
  value       = aws_s3_bucket.cloudtrail_logs.arn
}

output "s3_bucket_domain_name" {
  description = "Bucket domain name for CloudTrail logs"
  value       = aws_s3_bucket.cloudtrail_logs.bucket_domain_name
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch Log Group for CloudTrail"
  value       = var.enable_log_file_validation ? aws_cloudwatch_log_group.cloudtrail[0].arn : null
}

output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch Log Group for CloudTrail"
  value       = var.enable_log_file_validation ? aws_cloudwatch_log_group.cloudtrail[0].name : null
}