locals {
  account_id          = data.aws_caller_identity.current.account_id
  region              = data.aws_region.current.region
  bucket_name         = aws_ssm_parameter.bucket_name.value
  bucket_arn          = "arn:aws:s3:::${local.bucket_name}"
  sso_role_arn_prefix = "arn:aws:iam::${local.account_id}:role/aws-reserved/sso.amazonaws.com/${local.region}"
  truenas_policy_arn  = "arn:aws:iam::${local.account_id}:policy/${var.truenas_policy_name}"
}
