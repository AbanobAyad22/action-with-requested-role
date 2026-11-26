output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider."
  value       = aws_iam_openid_connect_provider.github.arn
}

output "github_actions_role_arn" {
  description = "Role ARN to place in the GitHub Actions workflow."
  value       = aws_iam_role.github_actions.arn
}

output "github_trusted_repository_and_branch" {
  description = "Repository and branch allowed to assume this role."
  value       = "repo:${var.github_owner}@118727612/${var.github_repository}@1470479928:ref:refs/heads/${var.github_branch}"
}
