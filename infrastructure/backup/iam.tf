resource "aws_iam_user" "truenas" {
  name = var.truenas_user_name

  # TrueNAS tags the user with a key tied to its access key. Keep it.
  lifecycle {
    ignore_changes = [tags]
  }
}

resource "aws_iam_group" "truenas" {
  name = var.truenas_group_name
}

resource "aws_iam_user_group_membership" "truenas" {
  user   = aws_iam_user.truenas.name
  groups = [aws_iam_group.truenas.name]
}

data "aws_iam_policy_document" "truenas" {
  statement {
    sid       = "ListBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [local.bucket_arn]
  }

  statement {
    sid       = "ReadWriteObjects"
    actions   = ["s3:PutObject", "s3:GetObject", "s3:PutObjectTagging", "s3:AbortMultipartUpload"]
    resources = ["${local.bucket_arn}/*"]
  }

  statement {
    sid       = "ListAllBuckets"
    actions   = ["s3:ListAllMyBuckets"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "truenas" {
  name        = var.truenas_policy_name
  description = "Allows TrueNAS to upload backups to the backup bucket."
  policy      = data.aws_iam_policy_document.truenas.json
}

resource "aws_iam_group_policy_attachment" "truenas" {
  group      = aws_iam_group.truenas.name
  policy_arn = aws_iam_policy.truenas.arn
}
