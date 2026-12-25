output "instance_arn" {
  description = "ARN of the IAM Identity Center instance."
  value       = local.instance_arn
}

output "admin_permission_set_arn" {
  description = "ARN of the administrator permission set."
  value       = module.admin_permission_set.arn
}
