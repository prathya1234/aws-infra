# CloudWatch Module Variables

variable "name_prefix" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for CloudWatch Logs encryption"
  type        = string
}

variable "log_groups" {
  description = "Map of log groups to create"
  type = map(object({
    retention_in_days = number
  }))
  default = {
    application = {
      retention_in_days = 14
    }
    access = {
      retention_in_days = 30
    }
    error = {
      retention_in_days = 90
    }
  }
}

variable "create_alarm_topic" {
  description = "Whether to create SNS topic for alarms"
  type        = bool
  default     = true
}

variable "alarm_email" {
  description = "Email address to send alarm notifications to"
  type        = string
  default     = null
}

variable "metric_alarms" {
  description = "Map of CloudWatch metric alarms to create"
  type = map(object({
    comparison_operator = string
    evaluation_periods  = number
    metric_name         = string
    namespace           = string
    period              = number
    statistic           = string
    threshold           = number
    alarm_description   = string
    alarm_actions       = optional(list(string), [])
    ok_actions          = optional(list(string), [])
    treat_missing_data  = optional(string, "missing")
    datapoints_to_alarm = optional(number)
    dimensions          = optional(map(string))
  }))
  default = {}
}

variable "custom_metrics" {
  description = "Map of custom metrics to create from log patterns"
  type = map(object({
    log_group_key = string
    pattern       = string
    metric_name   = string
    namespace     = string
    value         = optional(string, "1")
  }))
  default = {}
}

variable "create_dashboard" {
  description = "Whether to create CloudWatch dashboard"
  type        = bool
  default     = true
}

variable "log_insights_queries" {
  description = "Map of CloudWatch Logs Insights saved queries"
  type = map(object({
    log_group_keys = list(string)
    query_string   = string
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}