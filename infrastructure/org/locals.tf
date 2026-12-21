locals {
  instance_arn        = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id   = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]
  account_id          = data.aws_caller_identity.current.account_id
  region              = data.aws_region.current.region
  cloudtrail_arn      = "arn:aws:cloudtrail:${local.region}:${local.account_id}:trail/${var.cloudtrail_name}"
  sso_role_arn_prefix = "arn:aws:iam::${local.account_id}:role/aws-reserved/sso.amazonaws.com/${local.region}"
  state_bucket_arn    = "arn:aws:s3:::${var.state_bucket_name}"
}
