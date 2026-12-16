output "arn" {
  description = "ARN of the permission set."
  value       = aws_ssoadmin_permission_set.this.arn
}

output "name" {
  description = "Name of the permission set."
  value       = aws_ssoadmin_permission_set.this.name
}
