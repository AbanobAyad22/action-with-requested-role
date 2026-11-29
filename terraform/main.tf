terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# GitHub Actions OIDC identity provider in AWS IAM.
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  # GitHub OIDC root CA thumbprint (DigiCert Global Root G2).
  # AWS may retrieve the thumbprint automatically in supported provider/API versions;
  # explicitly setting it keeps this resource configuration compatible.
  # thumbprint_list = [
  #   "6938fd4d98bab03faadb97b34396831e3780aea1"
  # ]

  tags = {
    Name      = "GitHubActionsOIDC"
    ManagedBy = "Terraform"
  }
}

data "aws_iam_policy_document" "github_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Restrict access to the named repository's main branch.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_owner}@118727612/${var.github_repository}@1473522858:ref:refs/heads/${var.github_branch}"
      ]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name                 = var.iam_role_name
  description          = "Role assumed by GitHub Actions using OIDC"
  assume_role_policy  = data.aws_iam_policy_document.github_assume_role.json
  max_session_duration = 3600

  tags = {
    ManagedBy = "Terraform"
    Purpose   = "GitHubActions"
  }
}

# Full administrator permissions, as requested.
resource "aws_iam_role_policy_attachment" "administrator_access" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
