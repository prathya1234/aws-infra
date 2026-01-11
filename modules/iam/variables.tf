# IAM Module Variables

variable "name_prefix" {
  description = "Name prefix for all resources"
  type        = string
}

variable "trusted_account_arns" {
  description = "List of AWS account ARNs that can assume the cross-account role"
  type        = list(string)
}

variable "external_id" {
  description = "External ID for cross-account role assumption (for additional security)"
  type        = string
  sensitive   = true
}

variable "artifacts_bucket_arn" {
  description = "ARN of the S3 bucket for build artifacts"
  type        = string
}

variable "codecommit_repository_arn" {
  description = "ARN of the CodeCommit repository"
  type        = string
}

variable "notification_topic_arn" {
  description = "ARN of SNS topic for pipeline notifications"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}