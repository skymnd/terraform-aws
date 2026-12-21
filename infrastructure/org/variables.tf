variable "region" {
  description = "Region of the IAM Identity Center instance."
  type        = string
  default     = "eu-west-2"
}

variable "ergo_users_group_name" {
  description = "Display name of the group (provisioned from Authentik by SCIM) that may use Ergo."
  type        = string
  default     = "ergo-users"
}

variable "admin_group_name" {
  description = "Display name of the group (provisioned from Authentik by SCIM) that gets administrator access."
  type        = string
  default     = "aws-admins"
}

variable "ergo_permission_set_name" {
  description = "Name of the permission set that grants Ergo access."
  type        = string
  default     = "ErgoBedrock"
}

variable "ergo_session_duration" {
  description = "Session length for the Ergo permission set (ISO-8601). Maximum PT12H."
  type        = string
  default     = "PT8H"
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
  description = "Name of the customer-managed IAM policy that allows invoking Ergo."
  type        = string
  default     = "ErgoBedrockInvoke"
}

variable "admin_permission_set_name" {
  description = "Name of the administrator permission set. The existing AdministratorAccess permission set is imported."
  type        = string
  default     = "AdministratorAccess"
}

variable "admin_session_duration" {
  description = "Session length for the administrator permission set (ISO-8601). Matches the existing permission set."
  type        = string
  default     = "PT1H"
}

variable "terraform_state_permission_set_name" {
  description = "Name of the permission set used by the Terraform S3 backend."
  type        = string
  default     = "TerraformState"
}

variable "terraform_state_session_duration" {
  description = "Session length for the Terraform state permission set (ISO-8601). Matches the existing permission set."
  type        = string
  default     = "PT4H"
}

variable "state_bucket_name" {
  description = "S3 bucket that holds Terraform state. Passed in by Terragrunt from deployment/personal/backend.hcl."
  type        = string
}

variable "state_keys" {
  description = "State object keys (or key patterns) the backend may read and write. Units under deployment/ store state under aws/, so new units need no change here."
  type        = list(string)
  default = [
    "aws/*",
    "authentik/terraform.tfstate",
    "grafana/terraform.tfstate"
  ]
}

variable "cloudtrail_name" {
  description = "Name of the CloudTrail trail. The legacy us-east-1 trail is called management-events."
  type        = string
  default     = "management-events-eu-west-2"
}

variable "cloudtrail_retention_days" {
  description = "Days to keep CloudTrail logs in S3. Null keeps them forever."
  type        = number
  default     = 365
}

variable "cloudtrail_log_file_validation" {
  description = "Enable CloudTrail log file integrity validation."
  type        = bool
  default     = true
}

variable "cloudtrail_logs_retention_days" {
  description = "Retention of the trail's CloudWatch Logs group, in days."
  type        = number
  default     = 7
}

variable "total_budget_limit_usd" {
  description = "Monthly spend (USD) for the whole account. A forecast above this sends an alert."
  type        = number
  default     = 20
}
