module "ergo_invoke_policy" {
  source = "../../modules/iam/bedrock/invoke-policy"

  name                     = var.ergo_policy_name
  description              = "Allows invoking Amazon Ergo-1.0 through its cross-Region inference profile."
  inference_profile_region = var.bedrock_region
  inference_profile_ids    = [var.ergo_inference_profile_id]
  foundation_model_ids     = [var.ergo_foundation_model_id]
}

module "ergo_permission_set" {
  source = "../../modules/iam/identity-center/permission-set"

  instance_arn     = local.instance_arn
  name             = var.ergo_permission_set_name
  description      = "Invoke Amazon Ergo-1.0 on Bedrock. No other access."
  session_duration = var.ergo_session_duration

  customer_managed_policies = [{
    name = module.ergo_invoke_policy.name
    path = module.ergo_invoke_policy.path
  }]

  assignments = {
    ergo_users = {
      principal_id = data.aws_identitystore_group.ergo_users.group_id
      account_id   = local.account_id
    }
  }
}

# Imported from the existing AdministratorAccess permission set.
# The existing assignment of this permission set to the legacy "Admin" group is
# deliberately left unmanaged until the aws-admins assignment is verified.
module "admin_permission_set" {
  source = "../../modules/iam/identity-center/permission-set"

  instance_arn     = local.instance_arn
  name             = var.admin_permission_set_name
  session_duration = var.admin_session_duration

  managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]

  assignments = {
    admins = {
      principal_id = data.aws_identitystore_group.admins.group_id
      account_id   = local.account_id
    }
  }
}

# Permission set used only by the Terraform S3 backend (the `terraform-state`
# CLI profile). It can list the state bucket and read/write state under the
# prefixes in var.state_keys, nothing else. Resources are managed with a separate profile.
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
