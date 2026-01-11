# IAM Module Outputs

output "cross_account_terraform_role_arn" {
  description = "ARN of the cross-account Terraform role"
  value       = aws_iam_role.cross_account_terraform.arn
}

output "cross_account_terraform_role_name" {
  description = "Name of the cross-account Terraform role"
  value       = aws_iam_role.cross_account_terraform.name
}

output "codebuild_service_role_arn" {
  description = "ARN of the CodeBuild service role"
  value       = aws_iam_role.codebuild_service_role.arn
}

output "codebuild_service_role_name" {
  description = "Name of the CodeBuild service role"
  value       = aws_iam_role.codebuild_service_role.name
}

output "codepipeline_service_role_arn" {
  description = "ARN of the CodePipeline service role"
  value       = aws_iam_role.codepipeline_service_role.arn
}

output "codepipeline_service_role_name" {
  description = "Name of the CodePipeline service role"
  value       = aws_iam_role.codepipeline_service_role.name
}

output "eventbridge_service_role_arn" {
  description = "ARN of the EventBridge service role"
  value       = aws_iam_role.eventbridge_service_role.arn
}

output "eventbridge_service_role_name" {
  description = "Name of the EventBridge service role"
  value       = aws_iam_role.eventbridge_service_role.name
}