# EventBridge Module
# This module creates EventBridge rules for CI/CD pipeline automation

# EventBridge Rule for CodeCommit Repository State Changes
resource "aws_cloudwatch_event_rule" "codecommit_state_change" {
  count = var.enable_codecommit_trigger ? 1 : 0

  name        = "${var.name_prefix}-codecommit-state-change"
  description = "Trigger CodePipeline on CodeCommit repository state changes"

  event_pattern = jsonencode({
    source      = ["aws.codecommit"]
    detail-type = ["CodeCommit Repository State Change"]
    resources   = [var.codecommit_repository_arn]
    detail = {
      event = ["referenceCreated", "referenceUpdated"]
      referenceType = ["branch"]
      referenceName = var.trigger_branches
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codecommit-rule"
  })
}

# EventBridge Target for CodePipeline
resource "aws_cloudwatch_event_target" "codepipeline" {
  count = var.enable_codecommit_trigger ? 1 : 0

  rule      = aws_cloudwatch_event_rule.codecommit_state_change[0].name
  target_id = "TriggerCodePipeline"
  arn       = var.codepipeline_arn
  role_arn  = var.eventbridge_service_role_arn

  input_transformer {
    input_paths = {
      "branch" = "$.detail.referenceName"
      "repository" = "$.detail.repositoryName"
    }
    input_template = jsonencode({
      "source" = "aws.codecommit"
      "detail-type" = "Scheduled Event"
      "detail" = {
        "branch" = "<branch>"
        "repository" = "<repository>"
      }
    })
  }
}

# EventBridge Rule for Scheduled Builds (optional)
resource "aws_cloudwatch_event_rule" "scheduled_build" {
  count = var.enable_scheduled_builds ? 1 : 0

  name                = "${var.name_prefix}-scheduled-build"
  description         = "Trigger scheduled builds"
  schedule_expression = var.schedule_expression

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-scheduled-build-rule"
  })
}

# EventBridge Target for Scheduled CodeBuild
resource "aws_cloudwatch_event_target" "scheduled_codebuild" {
  count = var.enable_scheduled_builds ? 1 : 0

  rule      = aws_cloudwatch_event_rule.scheduled_build[0].name
  target_id = "TriggerScheduledBuild"
  arn       = var.codebuild_project_arn
  role_arn  = var.eventbridge_service_role_arn

  input = jsonencode({
    "sourceVersion" = var.default_branch
    "environmentVariablesOverride" = [
      {
        "name" = "BUILD_TYPE"
        "value" = "SCHEDULED"
      }
    ]
  })
}

# EventBridge Rule for Pipeline State Changes
resource "aws_cloudwatch_event_rule" "pipeline_state_change" {
  count = var.enable_pipeline_notifications ? 1 : 0

  name        = "${var.name_prefix}-pipeline-state-change"
  description = "Monitor CodePipeline execution state changes"

  event_pattern = jsonencode({
    source      = ["aws.codepipeline"]
    detail-type = ["CodePipeline Pipeline Execution State Change"]
    detail = {
      state = ["FAILED", "SUCCEEDED", "STARTED"]
      pipeline = [var.pipeline_name]
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-pipeline-state-rule"
  })
}

# EventBridge Target for Pipeline Notifications
resource "aws_cloudwatch_event_target" "pipeline_notifications" {
  count = var.enable_pipeline_notifications && var.notification_topic_arn != null ? 1 : 0

  rule      = aws_cloudwatch_event_rule.pipeline_state_change[0].name
  target_id = "PipelineNotifications"
  arn       = var.notification_topic_arn

  input_transformer {
    input_paths = {
      "pipeline" = "$.detail.pipeline"
      "state" = "$.detail.state"
      "execution-id" = "$.detail.execution-id"
    }
    input_template = jsonencode({
      "pipeline" = "<pipeline>"
      "state" = "<state>"
      "execution-id" = "<execution-id>"
      "message" = "Pipeline <pipeline> execution <execution-id> is <state>"
    })
  }
}

# EventBridge Rule for CodeBuild State Changes
resource "aws_cloudwatch_event_rule" "codebuild_state_change" {
  count = var.enable_build_notifications ? 1 : 0

  name        = "${var.name_prefix}-codebuild-state-change"
  description = "Monitor CodeBuild execution state changes"

  event_pattern = jsonencode({
    source      = ["aws.codebuild"]
    detail-type = ["CodeBuild Build State Change"]
    detail = {
      build-status = ["FAILED", "SUCCEEDED", "IN_PROGRESS", "STOPPED"]
      project-name = var.codebuild_project_names
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codebuild-state-rule"
  })
}

# EventBridge Target for CodeBuild Notifications
resource "aws_cloudwatch_event_target" "codebuild_notifications" {
  count = var.enable_build_notifications && var.notification_topic_arn != null ? 1 : 0

  rule      = aws_cloudwatch_event_rule.codebuild_state_change[0].name
  target_id = "CodeBuildNotifications"
  arn       = var.notification_topic_arn

  input_transformer {
    input_paths = {
      "project-name" = "$.detail.project-name"
      "build-status" = "$.detail.build-status"
      "build-id" = "$.detail.build-id"
    }
    input_template = jsonencode({
      "project-name" = "<project-name>"
      "build-status" = "<build-status>"
      "build-id" = "<build-id>"
      "message" = "CodeBuild project <project-name> build <build-id> is <build-status>"
    })
  }
}

# EventBridge Custom Bus (optional)
resource "aws_cloudwatch_event_bus" "custom" {
  count = var.create_custom_event_bus ? 1 : 0

  name         = "${var.name_prefix}-custom-bus"
  kms_key_id   = var.kms_key_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-custom-event-bus"
  })
}

# EventBridge Archive (optional)
resource "aws_cloudwatch_event_archive" "pipeline_events" {
  count = var.enable_event_archive ? 1 : 0

  name             = "${var.name_prefix}-pipeline-events-archive"
  event_source_arn = var.create_custom_event_bus ? aws_cloudwatch_event_bus.custom[0].arn : "arn:aws:events:${var.region}:${var.account_id}:event-bus/default"

  description      = "Archive of pipeline and build events"
  retention_days   = var.archive_retention_days

  event_pattern = jsonencode({
    source = ["aws.codepipeline", "aws.codebuild", "aws.codecommit"]
  })
}

# EventBridge Replay (for testing)
resource "aws_cloudwatch_event_replay" "pipeline_replay" {
  count = var.enable_event_replay ? 1 : 0

  name         = "${var.name_prefix}-pipeline-replay"
  description  = "Replay pipeline events for testing"
  event_source_arn = aws_cloudwatch_event_archive.pipeline_events[0].arn

  destination {
    arn      = var.create_custom_event_bus ? aws_cloudwatch_event_bus.custom[0].arn : "arn:aws:events:${var.region}:${var.account_id}:event-bus/default"
    filter_arn = null
  }

  event_start_time = var.replay_start_time
  event_end_time   = var.replay_end_time
}