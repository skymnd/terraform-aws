variable "bucket_name_parameter" {
  description = "SSM parameter (SecureString) that holds the backup bucket name. Created by hand so the name stays out of git."
  type        = string
  default     = "/backup/bucket-name"
}

variable "truenas_user_name" {
  description = "IAM user TrueNAS uses to upload backups."
  type        = string
  default     = "truenas_core_to_cloud"
}

variable "truenas_group_name" {
  description = "IAM group the TrueNAS user belongs to. The upload policy is attached to it."
  type        = string
  default     = "truenas_core_to_cloud"
}

variable "truenas_policy_name" {
  description = "Customer-managed IAM policy that allows TrueNAS to use the backup bucket."
  type        = string
  default     = "policy-upload-to-truenas-backup"
}

variable "admin_permission_set_name" {
  description = "Name of the administrator permission set that gets full access to the bucket."
  type        = string
  default     = "AdministratorAccess"
}
