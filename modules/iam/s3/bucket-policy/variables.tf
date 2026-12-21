variable "bucket" {
  description = "Name of the bucket the policy is attached to."
  type        = string
}

variable "enforce_tls" {
  description = "Add a statement that denies requests not made over TLS."
  type        = bool
  default     = true
}

variable "statements" {
  description = "Extra policy statements, added to the default ones. Resources must be full ARNs."
  type = list(object({
    sid       = optional(string)
    effect    = optional(string, "Allow")
    actions   = list(string)
    resources = list(string)
    principals = optional(list(object({
      type        = string
      identifiers = list(string)
    })), [])
    conditions = optional(list(object({
      test     = string
      variable = string
      values   = list(string)
    })), [])
  }))
  default = []
}
