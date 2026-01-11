# EventBridge Module Variables

variable "name_prefix" {
  description = "Name prefix for all resources"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "enable_codecommit_trigger" {
  description = "Enable EventBridge rule to trigger pipeline on CodeCommit changes"
  type        = bool
  default     = true
}

variable "codecommit_repository_arn" {
  description = "ARN of the CodeCommit repository"
  type        = string
  default     = null
}

variable "trigger_branches" {
  description = "List of branch names that should trigger the pipeline"
  type        = list(string)
  default     = ["main", "master"]
}

variable "codepipeline_arn" {
  description = "ARN of the CodePipeline to trigger"
  type        = string
  default     = null
}

variable "eventbridge_service_role_arn" {
  description = "ARN of the EventBridge service role"
  type        = string
}

variable "enable_scheduled_builds" {
  description = "Enable scheduled builds via EventBridge"
  type        = bool
  default     = false
}

variable "schedule_expression" {
  description = "Schedule expression for scheduled builds (e.g., 'rate(1 day)' or 'cron(0 2 * * ? *)')"
  type        = string
  default     = "rate(1 day)"
}

variable "codebuild_project_arn" {
  description = "ARN of the CodeBuild project for scheduled builds"
  type        = string
  default     = null
}

variable "default_branch" {
  description = "Default branch for scheduled builds"
  type        = string
  default     = "main"
}

variable "enable_pipeline_notifications" {
  description = "Enable EventBridge rule to monitor pipeline state changes"
  type        = bool
  default     = true
}

variable "pipeline_name" {
  description = "Name of the pipeline to monitor"
  type        = string
  default     = null
}

variable "enable_build_notifications" {
  description = "Enable EventBridge rule to monitor CodeBuild state changes"
  type        = bool
  default     = true
}

variable "codebuild_project_names" {
  description = "List of CodeBuild project names to monitor"
  type        = list(string)
  default     = []
}

variable "notification_topic_arn" {
  description = "ARN of SNS topic for notifications"
  type        = string
  default     = null
}

variable "create_custom_event_bus" {
  description = "Create a custom EventBridge event bus"
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "KMS key ID for EventBridge encryption"
  type        = string
  default     = null
}

variable "enable_event_archive" {
  description = "Enable EventBridge event archive"
  type        = bool
  default     = false
}

variable "archive_retention_days" {
  description = "Number of days to retain events in archive"
  type        = number
  default     = 30
}

variable "enable_event_replay" {
  description = "Enable EventBridge event replay capability"
  type        = bool
  default     = false
}

variable "replay_start_time" {
  description = "Start time for event replay (ISO 8601 format)"
  type        = string
  default     = null
}

variable "replay_end_time" {
  description = "End time for event replay (ISO 8601 format)"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}