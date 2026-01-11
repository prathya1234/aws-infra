# KMS Module Outputs

output "main_kms_key_id" {
  description = "The globally unique identifier for the main KMS key"
  value       = aws_kms_key.main.key_id
}

output "main_kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the main KMS key"
  value       = aws_kms_key.main.arn
}

output "main_kms_alias_name" {
  description = "The display name of the main KMS key alias"
  value       = aws_kms_alias.main.name
}

output "s3_kms_key_id" {
  description = "The globally unique identifier for the S3 KMS key"
  value       = aws_kms_key.s3.key_id
}

output "s3_kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the S3 KMS key"
  value       = aws_kms_key.s3.arn
}

output "s3_kms_alias_name" {
  description = "The display name of the S3 KMS key alias"
  value       = aws_kms_alias.s3.name
}

output "cloudwatch_kms_key_id" {
  description = "The globally unique identifier for the CloudWatch KMS key"
  value       = aws_kms_key.cloudwatch.key_id
}

output "cloudwatch_kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the CloudWatch KMS key"
  value       = aws_kms_key.cloudwatch.arn
}

output "cloudwatch_kms_alias_name" {
  description = "The display name of the CloudWatch KMS key alias"
  value       = aws_kms_alias.cloudwatch.name
}