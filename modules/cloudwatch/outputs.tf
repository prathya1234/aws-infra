# CloudWatch Module Outputs

output "log_group_names" {
  description = "Names of the created CloudWatch log groups"
  value       = { for k, v in aws_cloudwatch_log_group.application_logs : k => v.name }
}

output "log_group_arns" {
  description = "ARNs of the created CloudWatch log groups"
  value       = { for k, v in aws_cloudwatch_log_group.application_logs : k => v.arn }
}

output "alarm_topic_arn" {
  description = "ARN of the SNS topic for alarms"
  value       = var.create_alarm_topic ? aws_sns_topic.alarms[0].arn : null
}

output "alarm_topic_name" {
  description = "Name of the SNS topic for alarms"
  value       = var.create_alarm_topic ? aws_sns_topic.alarms[0].name : null
}

output "metric_alarm_names" {
  description = "Names of the created metric alarms"
  value       = { for k, v in aws_cloudwatch_metric_alarm.alarms : k => v.alarm_name }
}

output "metric_alarm_arns" {
  description = "ARNs of the created metric alarms"
  value       = { for k, v in aws_cloudwatch_metric_alarm.alarms : k => v.arn }
}

output "dashboard_url" {
  description = "URL of the CloudWatch dashboard"
  value       = var.create_dashboard ? "https://${var.region}.console.aws.amazon.com/cloudwatch/home?region=${var.region}#dashboards:name=${aws_cloudwatch_dashboard.main[0].dashboard_name}" : null
}

output "custom_metric_names" {
  description = "Names of the created custom metrics"
  value       = { for k, v in aws_cloudwatch_log_metric_filter.custom_metrics : k => v.name }
}