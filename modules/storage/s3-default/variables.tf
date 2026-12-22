variable "name" {
  description = "Bucket name."
  type        = string
}

variable "force_destroy" {
  description = "Allow Terraform to delete the bucket while it still contains objects."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Keep previous object versions."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "KMS key for default encryption. When null, SSE-S3 (AES256) is used."
  type        = string
  default     = null
}

variable "expiration_days" {
  description = "Delete objects (and noncurrent versions) after this many days. Null keeps them forever."
  type        = number
  default     = null
}

variable "abort_incomplete_multipart_days" {
  description = "Abort incomplete multipart uploads after this many days using a built-in rule. Null disables the built-in rule (for example when a custom rule in lifecycle_rules sets its own)."
  type        = number
  default     = 7
}

variable "transition_default_minimum_object_size" {
  description = "Minimum object size for lifecycle transitions: all_storage_classes_128K or varies_by_storage_class. Null leaves the provider default."
  type        = string
  default     = null
}

variable "lifecycle_rules" {
  description = "Extra lifecycle rules, added to the built-in ones."
  type = list(object({
    id            = string
    enabled       = optional(bool, true)
    filter_prefix = optional(string)
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })), [])
    noncurrent_transitions = optional(list(object({
      noncurrent_days           = number
      storage_class             = string
      newer_noncurrent_versions = optional(number)
    })), [])
    expiration_days              = optional(number)
    expired_object_delete_marker = optional(bool)
    noncurrent_expiration = optional(object({
      noncurrent_days           = number
      newer_noncurrent_versions = optional(number)
    }))
    abort_incomplete_multipart_days = optional(number)
  }))
  default = []
}

variable "tags" {
  description = "Tags for the bucket."
  type        = map(string)
  default     = {}
}
