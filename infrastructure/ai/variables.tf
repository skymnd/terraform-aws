variable "litellm_user_name" {
  description = "IAM user that owns the Bedrock API key LiteLLM uses."
  type        = string
  default     = "litellm-bedrock"
}

variable "bedrock_region" {
  description = "Region Bedrock is called from. The Ergo invoke policy allows the inference profile in this Region."
  type        = string
  default     = "eu-west-1"
}

variable "ergo_inference_profile_id" {
  description = "Inference profile ID for Amazon Ergo-1.0. Only the Global profile is available from EU Regions."
  type        = string
  default     = "global.amazon.ergo-1.0"
}

variable "ergo_foundation_model_id" {
  description = "Foundation model ID that the Ergo inference profile routes to."
  type        = string
  default     = "amazon.ergo-1.0"
}

variable "ergo_policy_name" {
  description = "Name of the customer-managed IAM policy that allows invoking Ergo. Differs from the old org policy (ErgoBedrockInvoke) so both can exist during the move."
  type        = string
  default     = "LiteLLMErgoInvoke"
}

variable "budget_limit_usd" {
  description = "Monthly spend (USD) that triggers budget notifications."
  type        = number
  default     = 20
}
