variable "name" {
  description = "Name of the customer-managed IAM policy."
  type        = string
}

variable "description" {
  description = "Description of the IAM policy."
  type        = string
  default     = "Allows invoking specific Amazon Bedrock models through cross-Region inference profiles."
}

variable "path" {
  description = "IAM path of the policy. Identity Center references customer-managed policies by name and path."
  type        = string
  default     = "/"
}

variable "inference_profile_ids" {
  description = "Inference profile IDs that may be invoked, e.g. [\"global.amazon.ergo-1.0\"]. Bedrock requires an inference profile for models without in-Region inference."
  type        = list(string)

  validation {
    condition     = length(var.inference_profile_ids) > 0
    error_message = "At least one inference profile ID is required."
  }
}

variable "foundation_model_ids" {
  description = "Foundation model IDs that the inference profiles route to, e.g. [\"amazon.ergo-1.0\"]. Needed because Bedrock authorises the underlying model in whichever Region serves the request."
  type        = list(string)

  validation {
    condition     = length(var.foundation_model_ids) > 0
    error_message = "At least one foundation model ID is required."
  }
}

variable "inference_profile_region" {
  description = "Region the inference profile is called from (the source Region), e.g. eu-west-1."
  type        = string
}

variable "tags" {
  description = "Tags applied to the policy."
  type        = map(string)
  default     = {}
}
