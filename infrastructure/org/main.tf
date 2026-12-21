module "state_bucket" {
  source = "../../modules/storage/s3-default"

  name = var.state_bucket_name
}

module "state_bucket_policy" {
  source = "../../modules/iam/s3/bucket-policy"

  bucket = module.state_bucket.id

  statements = [
    {
      sid        = "AdminReadWrite"
      actions    = ["s3:ListBucket", "s3:GetObject", "s3:PutObject"]
      resources  = [module.state_bucket.arn, "${module.state_bucket.arn}/*"]
      principals = [{ type = "AWS", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = ["${local.sso_role_arn_prefix}/AWSReservedSSO_${var.admin_permission_set_name}_*"]
      }]
    },
    {
      sid        = "TerraformStateReadWrite"
      actions    = ["s3:GetObject", "s3:PutObject"]
      resources  = [for key in var.state_keys : "${module.state_bucket.arn}/${key}"]
      principals = [{ type = "AWS", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = ["${local.sso_role_arn_prefix}/AWSReservedSSO_${var.terraform_state_permission_set_name}_*"]
      }]
    },
    {
      sid        = "TerraformStateList"
      actions    = ["s3:ListBucket"]
      resources  = [module.state_bucket.arn]
      principals = [{ type = "AWS", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = ["${local.sso_role_arn_prefix}/AWSReservedSSO_${var.terraform_state_permission_set_name}_*"]
      }]
    },
  ]
}
