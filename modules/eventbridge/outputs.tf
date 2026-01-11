# EventBridge Module Outputs

output "codecommit_rule_arn" {
  description = "ARN of the CodeCommit EventBridge rule"
  value       = var.enable_codecommit_trigger ? aws_cloudwatch_event_rule.codecommit_state_change[0].arn : null
}

output "codecommit_rule_name" {
  description = "Name of the CodeCommit EventBridge rule"
  value       = var.enable_codecommit_trigger ? aws_cloudwatch_event_rule.codecommit_state_change[0].name : null
}

output "scheduled_build_rule_arn" {
  description = "ARN of the scheduled build EventBridge rule"
  value       = var.enable_scheduled_builds ? aws_cloudwatch_event_rule.scheduled_build[0].arn : null
}

output "scheduled_build_rule_name" {
  description = "Name of the scheduled build EventBridge rule"
  value       = var.enable_scheduled_builds ? aws_cloudwatch_event_rule.scheduled_build[0].name : null
}

output "pipeline_state_rule_arn" {
  description = "ARN of the pipeline state change EventBridge rule"
  value       = var.enable_pipeline_notifications ? aws_cloudwatch_event_rule.pipeline_state_change[0].arn : null
}

output "pipeline_state_rule_name" {
  description = "Name of the pipeline state change EventBridge rule"
  value       = var.enable_pipeline_notifications ? aws_cloudwatch_event_rule.pipeline_state_change[0].name : null
}

output "codebuild_state_rule_arn" {
  description = "ARN of the CodeBuild state change EventBridge rule"
  value       = var.enable_build_notifications ? aws_cloudwatch_event_rule.codebuild_state_change[0].arn : null
}

output "codebuild_state_rule_name" {
  description = "Name of the CodeBuild state change EventBridge rule"
  value       = var.enable_build_notifications ? aws_cloudwatch_event_rule.codebuild_state_change[0].name : null
}

output "custom_event_bus_arn" {
  description = "ARN of the custom EventBridge event bus"
  value       = var.create_custom_event_bus ? aws_cloudwatch_event_bus.custom[0].arn : null
}

output "custom_event_bus_name" {
  description = "Name of the custom EventBridge event bus"
  value       = var.create_custom_event_bus ? aws_cloudwatch_event_bus.custom[0].name : null
}

output "event_archive_arn" {
  description = "ARN of the EventBridge event archive"
  value       = var.enable_event_archive ? aws_cloudwatch_event_archive.pipeline_events[0].arn : null
}

output "event_archive_name" {
  description = "Name of the EventBridge event archive"
  value       = var.enable_event_archive ? aws_cloudwatch_event_archive.pipeline_events[0].name : null
}