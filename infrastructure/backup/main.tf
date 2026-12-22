resource "aws_ssm_parameter" "bucket_name" {
  name        = var.bucket_name_parameter
  type        = "SecureString"
  description = "The bucket name to use for backups"
  value       = "managed-outside-terraform"

  lifecycle {
    ignore_changes = [value]
  }
}

module "bucket" {
  source = "../../modules/storage/s3-default"

  name               = local.bucket_name
  versioning_enabled = true

  # The bucket's own rule below sets the multipart abort period, so the
  # module's built-in 7 day rule is off.
  abort_incomplete_multipart_days        = null
  transition_default_minimum_object_size = "all_storage_classes_128K"

  lifecycle_rules = [
    {
      id = "deleteExpiredObjects"

      transitions = [{ days = 30, storage_class = "DEEP_ARCHIVE" }]

      noncurrent_transitions = [{
        noncurrent_days           = 30
        storage_class             = "DEEP_ARCHIVE"
        newer_noncurrent_versions = 1
      }]

      # Live objects are kept forever. Only delete markers and old noncurrent versions are cleaned up.
      expired_object_delete_marker = true

      noncurrent_expiration = {
        noncurrent_days           = 210
        newer_noncurrent_versions = 1
      }

      abort_incomplete_multipart_days = 7
    },
  ]
}

module "bucket_policy" {
  source = "../../modules/iam/s3/bucket-policy"

  bucket = module.bucket.id

  statements = [
    {
      sid        = "TruenasBackup"
      actions    = ["s3:PutObject", "s3:GetObject", "s3:ListBucket", "s3:GetBucketLocation", "s3:PutObjectTagging", "s3:AbortMultipartUpload"]
      resources  = [local.bucket_arn, "${local.bucket_arn}/*"]
      principals = [{ type = "AWS", identifiers = [aws_iam_user.truenas.arn] }]
    },
    {
      sid        = "DenyPermanentDelete"
      effect     = "Deny"
      actions    = ["s3:DeleteObjectVersion"]
      resources  = ["${local.bucket_arn}/*"]
      principals = [{ type = "*", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnNotEquals"
        variable = "aws:PrincipalArn"
        values   = ["arn:aws:iam::${local.account_id}:root"]
      }]
    },
    {
      sid        = "AdminFullAccess"
      actions    = ["s3:*"]
      resources  = [local.bucket_arn, "${local.bucket_arn}/*"]
      principals = [{ type = "AWS", identifiers = ["*"] }]
      conditions = [{
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = ["${local.sso_role_arn_prefix}/AWSReservedSSO_${var.admin_permission_set_name}_*"]
      }]
    },
  ]
}
