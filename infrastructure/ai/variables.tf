variable "region" {
  description = "Region for the ai unit resources."
  type        = string
  default     = "eu-west-1"
}

variable "budget_limit_usd" {
  description = "Monthly spend (USD) that triggers budget notifications."
  type        = number
  default     = 20
}

variable "budget_notification_emails" {
  description = "Email addresses notified by the budget. Set in deployment/personal/ai/local.tfvars (git ignored)."
  type        = list(string)

  validation {
    condition     = length(var.budget_notification_emails) > 0
    error_message = "At least one email address is required for the budget notifications."
  }
}
