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
