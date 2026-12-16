data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "this" {
  statement {
    sid    = "InvokeBedrockModels"
    effect = "Allow"

    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]

    resources = concat(
      [
        for id in var.inference_profile_ids :
        "arn:aws:bedrock:${var.inference_profile_region}:${data.aws_caller_identity.current.account_id}:inference-profile/${id}"
      ],
      [
        # An empty-or-wildcard Region segment is required: global and geo inference
        # profiles are routed to foundation models in other Regions.
        for id in var.foundation_model_ids :
        "arn:aws:bedrock:*::foundation-model/${id}"
      ],
    )
  }
}

resource "aws_iam_policy" "this" {
  name        = var.name
  path        = var.path
  description = var.description
  policy      = data.aws_iam_policy_document.this.json
  tags        = var.tags
}
