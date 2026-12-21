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

variable "tags" {
  description = "Tags for the bucket."
  type        = map(string)
  default     = {}
}
