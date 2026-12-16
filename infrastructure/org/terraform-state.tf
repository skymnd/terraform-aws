# Permission set used only by the Terraform S3 backend (the `terraform-state`
# CLI profile). It can list the state bucket and read/write state under the
# prefixes in var.state_keys, nothing else. Resources are managed with a separate profile.

locals {
  state_bucket_arn = "arn:aws:s3:::${var.state_bucket_name}"
}

data "aws_iam_policy_document" "terraform_state" {
  statement {
    sid       = "TerraformStateList"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket_arn]
  }

  statement {
    sid    = "TerraformStateReadWrite"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
    ]
    resources = [for key in var.state_keys : "${local.state_bucket_arn}/${key}"]
  }
}

module "terraform_state_permission_set" {
  source = "../../modules/iam/identity-center/permission-set"

  instance_arn     = local.instance_arn
  name             = var.terraform_state_permission_set_name
  description      = "Allows Terraform to manage state in S3"
  session_duration = var.terraform_state_session_duration
  inline_policy    = data.aws_iam_policy_document.terraform_state.json

  assignments = {
    admins = {
      principal_id = data.aws_identitystore_group.admins.group_id
      account_id   = local.account_id
    }
  }
}
