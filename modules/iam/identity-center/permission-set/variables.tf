variable "instance_arn" {
  description = "ARN of the IAM Identity Center instance."
  type        = string
}

variable "name" {
  description = "Name of the permission set."
  type        = string
}

variable "description" {
  description = "Description of the permission set."
  type        = string
  default     = null
}

variable "session_duration" {
  description = "Length of time a session lasts, as an ISO-8601 duration (e.g. PT8H). Maximum PT12H."
  type        = string
  default     = "PT1H"
}

variable "managed_policy_arns" {
  description = "AWS managed policy ARNs to attach."
  type        = list(string)
  default     = []
}

variable "customer_managed_policies" {
  description = "Customer-managed policies to attach, referenced by name and path. The policy must exist in every account the permission set is assigned to."
  type = list(object({
    name = string
    path = optional(string, "/")
  }))
  default = []
}

variable "inline_policy" {
  description = "Inline policy JSON for the permission set."
  type        = string
  default     = null
}

variable "assignments" {
  description = "Assignments of this permission set, keyed by an arbitrary stable name."
  type = map(object({
    principal_id   = string
    principal_type = optional(string, "GROUP")
    account_id     = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to the permission set."
  type        = map(string)
  default     = {}
}
