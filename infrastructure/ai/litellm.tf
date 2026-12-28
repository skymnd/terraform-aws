# Identity LiteLLM uses to call Ergo on Bedrock. LiteLLM runs on the homelab, so it
# authenticates with a long-lived Bedrock API key (an IAM service-specific credential).
#
# The key itself is NOT managed here, so the secret never enters Terraform state.
# Create it by hand after applying, with an expiry:
#
#   aws iam create-service-specific-credential \
#     --user-name litellm-bedrock \
#     --service-name bedrock.amazonaws.com \
#     --credential-age-days 90
#
# Put `ServiceApiKeyValue` into AWS_BEARER_TOKEN_BEDROCK in the litellm repo's .env.
resource "aws_iam_user" "litellm" {
  name = var.litellm_user_name
}

module "ergo_invoke_policy" {
  source = "../../modules/iam/bedrock/invoke-policy"

  name                     = var.ergo_policy_name
  description              = "Allows invoking Amazon Ergo-1.0 through its cross-Region inference profile."
  inference_profile_region = var.bedrock_region
  inference_profile_ids    = [var.ergo_inference_profile_id]
  foundation_model_ids     = [var.ergo_foundation_model_id]
}

resource "aws_iam_user_policy_attachment" "litellm_invoke" {
  user       = aws_iam_user.litellm.name
  policy_arn = module.ergo_invoke_policy.arn
}

# GPT-6 Luna, which Mealie uses through LiteLLM. If the first call is denied, check that
# OpenAI's model terms have been accepted in the Bedrock console, and whether the error
# names the account's default project (arn:aws:bedrock:<region>:<account>:project/default)
# as a missing resource.
module "luna_invoke_policy" {
  source = "../../modules/iam/bedrock/invoke-policy"

  name                     = var.luna_policy_name
  description              = "Allows invoking OpenAI GPT-6 Luna through its cross-Region inference profile."
  inference_profile_region = var.bedrock_region
  inference_profile_ids    = [var.luna_inference_profile_id]
  foundation_model_ids     = [var.luna_foundation_model_id]
}

resource "aws_iam_user_policy_attachment" "litellm_invoke_luna" {
  user       = aws_iam_user.litellm.name
  policy_arn = module.luna_invoke_policy.arn
}

# Bedrock API keys also need this action on the key's user. It grants no model
# access by itself, the invoke policy above decides which models can be called.
data "aws_iam_policy_document" "litellm_bearer_token" {
  statement {
    sid       = "UseBedrockApiKey"
    actions   = ["bedrock:CallWithBearerToken"]
    resources = ["*"]
  }
}

resource "aws_iam_user_policy" "litellm_bearer_token" {
  name   = "bedrock-api-key"
  user   = aws_iam_user.litellm.name
  policy = data.aws_iam_policy_document.litellm_bearer_token.json
}
