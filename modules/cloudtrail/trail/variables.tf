variable "name" {
  description = "Trail name."
  type        = string
}

variable "s3_bucket_name" {
  description = "Existing bucket that receives the logs. Its policy must already allow CloudTrail to write."
  type        = string
}

variable "s3_key_prefix" {
  description = "Prefix for log objects in the bucket."
  type        = string
  default     = null
}

variable "is_multi_region_trail" {
  description = "Log every region."
  type        = bool
  default     = true
}

variable "include_global_service_events" {
  description = "Log global service events such as IAM."
  type        = bool
  default     = true
}

variable "enable_log_file_validation" {
  description = "Enable log file integrity validation."
  type        = bool
  default     = false
}

variable "enable_cloudwatch_logs" {
  description = "Create a CloudWatch Logs group and IAM role and stream the trail to it."
  type        = bool
  default     = true
}

variable "cloudwatch_logs_retention_days" {
  description = "Retention of the CloudWatch Logs group, in days."
  type        = number
  default     = 7
}

variable "enable_root_login_alarm" {
  description = "Alarm on root console logins. Needs enable_cloudwatch_logs."
  type        = bool
  default     = true
}

variable "alarm_email" {
  description = "Email address subscribed to the alarm. It must confirm the subscription from the email AWS sends. Null creates the topic without a subscription."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags for the trail."
  type        = map(string)
  default     = {}
}
