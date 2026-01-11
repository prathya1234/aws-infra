# CloudWatch Module
# This module creates CloudWatch log groups, metric alarms, and dashboards

# Log Groups
resource "aws_cloudwatch_log_group" "application_logs" {
  for_each = var.log_groups

  name              = "/aws/${var.name_prefix}/${each.key}"
  retention_in_days = each.value.retention_in_days
  kms_key_id        = var.kms_key_id

  tags = merge(var.common_tags, {
    Name        = "${var.name_prefix}-${each.key}-log-group"
    Environment = var.environment
  })
}

# SNS Topic for Alarms
resource "aws_sns_topic" "alarms" {
  count = var.create_alarm_topic ? 1 : 0

  name         = "${var.name_prefix}-cloudwatch-alarms"
  display_name = "CloudWatch Alarms for ${var.name_prefix}"
  kms_master_key_id = var.kms_key_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-alarms-topic"
  })
}

# SNS Topic Subscription
resource "aws_sns_topic_subscription" "alarm_email" {
  count = var.create_alarm_topic && var.alarm_email != null ? 1 : 0

  topic_arn = aws_sns_topic.alarms[0].arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Metric Alarms
resource "aws_cloudwatch_metric_alarm" "alarms" {
  for_each = var.metric_alarms

  alarm_name          = "${var.name_prefix}-${each.key}"
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  metric_name         = each.value.metric_name
  namespace           = each.value.namespace
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  alarm_description   = each.value.alarm_description
  alarm_actions       = var.create_alarm_topic ? [aws_sns_topic.alarms[0].arn] : each.value.alarm_actions
  ok_actions          = var.create_alarm_topic ? [aws_sns_topic.alarms[0].arn] : each.value.ok_actions
  treat_missing_data  = each.value.treat_missing_data
  datapoints_to_alarm = each.value.datapoints_to_alarm

  dynamic "dimensions" {
    for_each = each.value.dimensions != null ? [each.value.dimensions] : []
    content {
      for k, v in dimensions.value : k => v
    }
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${each.key}-alarm"
  })
}

# Custom Metrics
resource "aws_cloudwatch_log_metric_filter" "custom_metrics" {
  for_each = var.custom_metrics

  name           = "${var.name_prefix}-${each.key}"
  log_group_name = aws_cloudwatch_log_group.application_logs[each.value.log_group_key].name
  pattern        = each.value.pattern

  metric_transformation {
    name      = each.value.metric_name
    namespace = each.value.namespace
    value     = each.value.value
  }
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  count = var.create_dashboard ? 1 : 0

  dashboard_name = "${var.name_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            for k, v in var.metric_alarms : [
              v.namespace,
              v.metric_name,
              v.dimensions
            ]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.region
          title   = "Key Metrics"
          period  = 300
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 6
        width  = 24
        height = 6

        properties = {
          query   = "SOURCE '${aws_cloudwatch_log_group.application_logs[keys(var.log_groups)[0]].name}' | fields @timestamp, @message | sort @timestamp desc | limit 20"
          region  = var.region
          title   = "Recent Log Events"
          view    = "table"
        }
      }
    ]
  })
}

# Log Insights Queries
resource "aws_cloudwatch_query_definition" "queries" {
  for_each = var.log_insights_queries

  name = "${var.name_prefix}-${each.key}"

  log_group_names = [
    for log_group_key in each.value.log_group_keys :
    aws_cloudwatch_log_group.application_logs[log_group_key].name
  ]

  query_string = each.value.query_string
}