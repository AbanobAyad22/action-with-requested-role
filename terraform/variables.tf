variable "aws_region" {
  description = "AWS region for the Terraform provider."
  type        = string
  default     = "eu-central-1"
}

variable "aws_profile" {
  description = "Local AWS CLI profile used to run Terraform. Set null to use the default credential chain."
  type        = string
  default     = "test"
  nullable    = true
}

variable "aws_account_id" {
  description = "AWS account ID expected for this deployment."
  type        = string
  default     = "110844250998"

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must be a 12-digit AWS account ID."
  }
}

variable "github_owner" {
  description = "GitHub username or organization that owns the repository."
  type        = string
  default     = "AbanobAyad22"
}

variable "github_repository" {
  description = "Exact GitHub repository name permitted to assume the role."
  type        = string
  default     = "action-with-requested-role"
}

variable "github_branch" {
  description = "Branch permitted to assume the role."
  type        = string
  default     = "main"
}

variable "iam_role_name" {
  description = "IAM role name for GitHub Actions."
  type        = string
  default     = "GitHubFullAccessRole"
}
