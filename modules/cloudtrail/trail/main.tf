# Management events trail. The trail's home region is the region of the aws provider.
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

locals {
  # Built from the name rather than the trail resource so the IAM role's trust
  # policy does not depend on the trail, which depends on the role.
  trail_arn = "arn:aws:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/${var.name}"
}

resource "aws_cloudwatch_log_group" "this" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  name              = "/aws/cloudtrail/${var.name}"
  retention_in_days = var.cloudwatch_logs_retention_days
  tags              = var.tags
}

data "aws_iam_policy_document" "assume" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }
  }
}

data "aws_iam_policy_document" "logs" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  statement {
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.this[0].arn}:log-stream:*"]
  }
}

resource "aws_iam_role" "cloudwatch" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  name               = "${var.name}-cloudwatch-logs"
  assume_role_policy = data.aws_iam_policy_document.assume[0].json
  tags               = var.tags
}

resource "aws_iam_role_policy" "cloudwatch" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  name   = "write-logs"
  role   = aws_iam_role.cloudwatch[0].id
  policy = data.aws_iam_policy_document.logs[0].json
}
locals {
  root_login_alarm = var.enable_cloudwatch_logs && var.enable_root_login_alarm
}

resource "aws_cloudwatch_log_metric_filter" "root_login" {
  count = local.root_login_alarm ? 1 : 0

  name           = "${var.name}-root-login"
  log_group_name = aws_cloudwatch_log_group.this[0].name
  pattern        = "{ ($.userIdentity.type = \"Root\") && ($.eventName = \"ConsoleLogin\") }"

  metric_transformation {
    name      = "RootLogin"
    namespace = "CloudTrailMetrics/${var.name}"
    value     = "1"
  }
}

resource "aws_sns_topic" "alarms" {
  count = local.root_login_alarm ? 1 : 0

  name = "${var.name}-alarms"
  tags = var.tags
}

resource "aws_sns_topic_subscription" "alarm_email" {
  count = local.root_login_alarm && var.alarm_email != null ? 1 : 0

  topic_arn = aws_sns_topic.alarms[0].arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

resource "aws_cloudwatch_metric_alarm" "root_login" {
  count = local.root_login_alarm ? 1 : 0

  alarm_name          = "${var.name}-root-login"
  alarm_description   = "The root user signed in to the AWS console."
  namespace           = aws_cloudwatch_log_metric_filter.root_login[0].metric_transformation[0].namespace
  metric_name         = aws_cloudwatch_log_metric_filter.root_login[0].metric_transformation[0].name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms[0].arn]
  tags                = var.tags
}

resource "aws_cloudtrail" "this" {
  name                          = var.name
  s3_bucket_name                = var.s3_bucket_name
  s3_key_prefix                 = var.s3_key_prefix
  is_multi_region_trail         = var.is_multi_region_trail
  include_global_service_events = var.include_global_service_events
  enable_log_file_validation    = var.enable_log_file_validation
  cloud_watch_logs_group_arn    = var.enable_cloudwatch_logs ? "${aws_cloudwatch_log_group.this[0].arn}:*" : null
  cloud_watch_logs_role_arn     = var.enable_cloudwatch_logs ? aws_iam_role.cloudwatch[0].arn : null
  tags                          = var.tags

  # The role's permissions must exist before CloudTrail validates delivery.
  depends_on = [aws_iam_role_policy.cloudwatch]

  advanced_event_selector {
    name = "Management events selector"

    field_selector {
      field  = "eventCategory"
      equals = ["Management"]
    }
  }
}
