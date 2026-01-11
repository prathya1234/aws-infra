# CloudTrail Module Variables

variable "name_prefix" {
  description = "Name prefix for all resources"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for S3 bucket encryption"
  type        = string
}

variable "cloudwatch_kms_key_id" {
  description = "KMS key ID for CloudWatch Logs encryption"
  type        = string
  default     = null
}

variable "s3_key_prefix" {
  description = "Prefix for CloudTrail logs in S3 bucket"
  type        = string
  default     = "cloudtrail-logs"
}

variable "include_global_service_events" {
  description = "Whether the trail is publishing events from global services such as IAM to the log files"
  type        = bool
  default     = true
}

variable "is_multi_region_trail" {
  description = "Whether the trail is a multi-region trail"
  type        = bool
  default     = true
}

variable "enable_log_file_validation" {
  description = "Whether log file integrity validation is enabled"
  type        = bool
  default     = true
}

variable "enable_logging" {
  description = "Whether the CloudTrail is currently logging AWS API calls"
  type        = bool
  default     = true
}

variable "enable_lifecycle" {
  description = "Enable S3 lifecycle management for log retention"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Number of days to retain CloudTrail logs in S3"
  type        = number
  default     = 90
}

variable "cloudwatch_log_retention_days" {
  description = "Number of days to retain CloudTrail logs in CloudWatch"
  type        = number
  default     = 14
}

variable "force_destroy" {
  description = "Whether to force destroy the S3 bucket (useful for testing)"
  type        = bool
  default     = false
}

variable "event_selectors" {
  description = "List of event selectors for the CloudTrail"
  type = list(object({
    read_write_type                   = optional(string, "All")
    include_management_events         = optional(bool, true)
    exclude_management_event_sources = optional(list(string), [])
    data_resources = optional(list(object({
      type   = string
      values = list(string)
    })), [])
  }))
  default = []
}

variable "advanced_event_selectors" {
  description = "List of advanced event selectors for the CloudTrail"
  type = list(object({
    name = string
    field_selectors = list(object({
      field           = string
      equals          = optional(list(string))
      not_equals      = optional(list(string))
      starts_with     = optional(list(string))
      ends_with       = optional(list(string))
      not_starts_with = optional(list(string))
      not_ends_with   = optional(list(string))
    }))
  }))
  default = []
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}