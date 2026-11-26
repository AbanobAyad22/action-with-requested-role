# GitHub Actions to AWS using Terraform (OIDC)

This Terraform project creates:
- GitHub OIDC provider in AWS IAM
- IAM role trusted by one GitHub repository and branch
- AdministratorAccess policy attachment
- Outputs for use in GitHub Actions

## Before you apply

1. Use an AWS identity that can create IAM OIDC providers, roles, and policy attachments.
2. Confirm the active AWS account is `110844250998`.
3. Copy `terraform.tfvars.example` to `terraform.tfvars`.
4. Set `github_repository` to the exact repository name.
5. Match `github_owner` capitalization exactly to the `repository_owner` OIDC claim; IAM's `StringEquals` condition is case-sensitive.

## Deploy

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Confirm the plan before applying.

## Use the role in GitHub Actions

In the workflow, add:

```yaml
permissions:
  id-token: write
  contents: read
```

Then configure credentials:

```yaml
- name: Configure AWS credentials
  uses: aws-actions/configure-aws-credentials@v6
  with:
    role-to-assume: <ROLE_ARN_FROM_TERRAFORM_OUTPUT>
    aws-region: eu-central-1

- name: Verify identity
  run: aws sts get-caller-identity
```

The role trust policy is restricted to the configured repository and branch.
Do not use this administrator role from untrusted pull-request workflows.

## Granting role access to an IAM user

The `githubactions` repository has an `AWS Access Request` issue form. After an
approved request is opened, its workflow attaches the matching
`AssumeAdminAccessRole` or `AssumeEC2FullAccessRole` managed policy to the
specified IAM user. This allows the user to call `sts:AssumeRole` for the
corresponding role; access remains until the policy is detached.

Before using the workflow:

1. Configure the GitHub Actions environment named `iam-access-grants` with
   required reviewers. The workflow waits for environment approval before it
   makes AWS changes.
2. Ensure the `AssumeAdminAccessRole` and `AssumeEC2FullAccessRole` policies
   from `role.tf` have been deployed.
3. Ensure the GitHub OIDC role can attach those policies to IAM users. The
   current `GitHubFullAccessRole` has `AdministratorAccess`; for production,
   replace that with narrowly scoped `iam:AttachUserPolicy` permissions for
   the two policy ARNs and intended IAM users.
4. Remove access by detaching the corresponding assume-role policy from the
   IAM user.

## If the OIDC provider already exists

Terraform will report a duplicate provider error if the provider was created manually.
Import it into Terraform state instead of trying to create it again:

```bash
terraform import aws_iam_openid_connect_provider.github arn:aws:iam::110844250998:oidc-provider/token.actions.githubusercontent.com
``` 

Then run `terraform plan` and review any changes before applying.
