# IAM Module
# This module creates IAM roles, policies, and cross-account trust relationships

# Cross-Account Role for Terraform Execution
resource "aws_iam_role" "cross_account_terraform" {
  name = "${var.name_prefix}-cross-account-terraform-role"
  path = "/"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = var.trusted_account_arns
        }
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.external_id
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-cross-account-terraform-role"
  })
}

# Policy for Terraform Cross-Account Role
resource "aws_iam_policy" "cross_account_terraform_policy" {
  name        = "${var.name_prefix}-cross-account-terraform-policy"
  description = "Policy for cross-account Terraform operations"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          # EC2 Permissions
          "ec2:*",

          # VPC Permissions
          "vpc:*",

          # ELB Permissions
          "elasticloadbalancing:*",

          # IAM Permissions (limited)
          "iam:GetRole",
          "iam:GetRolePolicy",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListAttachedRolePolicies",
          "iam:ListRolePolicies",
          "iam:ListInstanceProfilesForRole",
          "iam:PassRole",

          # CloudWatch Permissions
          "cloudwatch:*",
          "logs:*",

          # S3 Permissions
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:GetBucketVersioning",

          # KMS Permissions
          "kms:Describe*",
          "kms:List*",
          "kms:Get*",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",

          # CloudTrail Permissions
          "cloudtrail:CreateTrail",
          "cloudtrail:UpdateTrail",
          "cloudtrail:DeleteTrail",
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:StartLogging",
          "cloudtrail:StopLogging",

          # EventBridge Permissions
          "events:*",

          # SSM Permissions
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:PutParameter",
          "ssm:DeleteParameter",

          # Support for tagging
          "tag:GetResources",
          "tag:TagResources",
          "tag:UntagResources"
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.common_tags
}

# Attach Policy to Cross-Account Role
resource "aws_iam_role_policy_attachment" "cross_account_terraform" {
  role       = aws_iam_role.cross_account_terraform.name
  policy_arn = aws_iam_policy.cross_account_terraform_policy.arn
}

# CodeBuild Service Role
resource "aws_iam_role" "codebuild_service_role" {
  name = "${var.name_prefix}-codebuild-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codebuild-service-role"
  })
}

# CodeBuild Service Role Policy
resource "aws_iam_policy" "codebuild_service_policy" {
  name        = "${var.name_prefix}-codebuild-service-policy"
  description = "Policy for CodeBuild service role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.artifacts_bucket_arn,
          "${var.artifacts_bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codecommit:GitPull",
          "codecommit:GitPush",
          "codecommit:GetBranch",
          "codecommit:GetCommit",
          "codecommit:GetRepository",
          "codecommit:ListBranches",
          "codecommit:ListRepositories"
        ]
        Resource = var.codecommit_repository_arn
      },
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Resource = [
          aws_iam_role.cross_account_terraform.arn,
          "arn:aws:iam::*:role/${var.name_prefix}-cross-account-terraform-role"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]
        Resource = "arn:aws:ssm:*:*:parameter/${var.name_prefix}/*"
      }
    ]
  })

  tags = var.common_tags
}

# Attach Policy to CodeBuild Service Role
resource "aws_iam_role_policy_attachment" "codebuild_service" {
  role       = aws_iam_role.codebuild_service_role.name
  policy_arn = aws_iam_policy.codebuild_service_policy.arn
}

# CodePipeline Service Role
resource "aws_iam_role" "codepipeline_service_role" {
  name = "${var.name_prefix}-codepipeline-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codepipeline.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codepipeline-service-role"
  })
}

# CodePipeline Service Role Policy
resource "aws_iam_policy" "codepipeline_service_policy" {
  name        = "${var.name_prefix}-codepipeline-service-policy"
  description = "Policy for CodePipeline service role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketVersioning",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.artifacts_bucket_arn,
          "${var.artifacts_bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codecommit:CancelUploadArchive",
          "codecommit:GetBranch",
          "codecommit:GetCommit",
          "codecommit:GetRepository",
          "codecommit:ListBranches",
          "codecommit:ListRepositories",
          "codecommit:UploadArchive",
          "codecommit:GetUploadArchiveStatus"
        ]
        Resource = var.codecommit_repository_arn
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = "arn:aws:codebuild:*:*:project/${var.name_prefix}-*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = var.notification_topic_arn != null ? var.notification_topic_arn : "*"
      }
    ]
  })

  tags = var.common_tags
}

# Attach Policy to CodePipeline Service Role
resource "aws_iam_role_policy_attachment" "codepipeline_service" {
  role       = aws_iam_role.codepipeline_service_role.name
  policy_arn = aws_iam_policy.codepipeline_service_policy.arn
}

# EventBridge Service Role
resource "aws_iam_role" "eventbridge_service_role" {
  name = "${var.name_prefix}-eventbridge-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-eventbridge-service-role"
  })
}

# EventBridge Service Role Policy
resource "aws_iam_policy" "eventbridge_service_policy" {
  name        = "${var.name_prefix}-eventbridge-service-policy"
  description = "Policy for EventBridge service role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "codepipeline:StartPipelineExecution"
        ]
        Resource = "arn:aws:codepipeline:*:*:${var.name_prefix}-*"
      }
    ]
  })

  tags = var.common_tags
}

# Attach Policy to EventBridge Service Role
resource "aws_iam_role_policy_attachment" "eventbridge_service" {
  role       = aws_iam_role.eventbridge_service_role.name
  policy_arn = aws_iam_policy.eventbridge_service_policy.arn
}