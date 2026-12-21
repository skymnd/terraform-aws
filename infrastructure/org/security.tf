module "cloudtrail_bucket" {
  source = "../../modules/storage/s3-default"

  name            = "cloudtrail-logs-${local.account_id}-${local.region}"
  expiration_days = var.cloudtrail_retention_days
}

module "cloudtrail_bucket_policy" {
  source = "../../modules/iam/s3/bucket-policy"

  bucket = module.cloudtrail_bucket.id

  statements = [
    {
      sid        = "AWSCloudTrailAclCheck"
      actions    = ["s3:GetBucketAcl"]
      resources  = [module.cloudtrail_bucket.arn]
      principals = [{ type = "Service", identifiers = ["cloudtrail.amazonaws.com"] }]
      conditions = [{ test = "StringEquals", variable = "aws:SourceArn", values = [local.cloudtrail_arn] }]
    },
    {
      sid        = "AWSCloudTrailWrite"
      actions    = ["s3:PutObject"]
      resources  = ["${module.cloudtrail_bucket.arn}/AWSLogs/${local.account_id}/*"]
      principals = [{ type = "Service", identifiers = ["cloudtrail.amazonaws.com"] }]
      conditions = [
        { test = "StringEquals", variable = "aws:SourceArn", values = [local.cloudtrail_arn] },
        { test = "StringEquals", variable = "s3:x-amz-acl", values = ["bucket-owner-full-control"] },
      ]
    },
    {
      # The role behind the admin permission set is created by Identity Center
      # with a generated suffix, so match it by name instead of by full ARN.
      sid        = "AdminReadLogs"
      actions    = ["s3:GetBucketLocation", "s3:ListBucket", "s3:GetObject"]
      resources  = [module.cloudtrail_bucket.arn, "${module.cloudtrail_bucket.arn}/*"]
      principals = [{ type = "AWS", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = ["${local.sso_role_arn_prefix}/AWSReservedSSO_${var.admin_permission_set_name}_*"]
      }]
    },
    {
      # Protects the logs from deletion and the policy from edits. Only the
      # account root user is exempt (break glass), so changing this policy again
      # means signing in as root. Lifecycle expiry is done by S3 and is not affected.
      sid        = "DenyDeleteAndPolicyChanges"
      effect     = "Deny"
      actions    = ["s3:DeleteObject", "s3:DeleteObjectVersion", "s3:PutBucketPolicy", "s3:DeleteBucketPolicy"]
      resources  = [module.cloudtrail_bucket.arn, "${module.cloudtrail_bucket.arn}/*"]
      principals = [{ type = "*", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnNotEquals"
        variable = "aws:PrincipalArn"
        values   = ["arn:aws:iam::${local.account_id}:root"]
      }]
    },
  ]
}

module "cloudtrail" {
  source = "../../modules/cloudtrail/trail"

  name                           = var.cloudtrail_name
  s3_bucket_name                 = module.cloudtrail_bucket.id
  enable_log_file_validation     = var.cloudtrail_log_file_validation
  cloudwatch_logs_retention_days = var.cloudtrail_logs_retention_days
  alarm_email                    = data.aws_organizations_organization.this.master_account_email

  # The bucket policy must allow CloudTrail before the trail points at the bucket.
  depends_on = [module.cloudtrail_bucket_policy]
}

# Account-wide guardrails.

# Backstop for the per-bucket public access blocks. Applies to every bucket in the account.
resource "aws_s3_account_public_access_block" "this" {
  account_id = local.account_id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# New EBS volumes are encrypted. This setting is per region, so it covers var.region only.
resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

# Opts the whole organization out of AWS AI services using customer content to
# train or improve their models. The policy type is already enabled on the root.
resource "aws_organizations_policy" "ai_opt_out" {
  name        = "ai-services-opt-out"
  description = "Opt out of AI services content use for all services."
  type        = "AISERVICES_OPT_OUT_POLICY"
  content = jsonencode({
    services = {
      default = {
        opt_out_policy = {
          "@@assign" = "optOut"
        }
      }
    }
  })
}

resource "aws_organizations_policy_attachment" "ai_opt_out" {
  policy_id = aws_organizations_policy.ai_opt_out.id
  target_id = data.aws_organizations_organization.this.roots[0].id
}
