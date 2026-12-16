output "name" {
  description = "Name of the IAM policy."
  value       = aws_iam_policy.this.name
}

output "path" {
  description = "IAM path of the policy."
  value       = aws_iam_policy.this.path
}

output "arn" {
  description = "ARN of the IAM policy."
  value       = aws_iam_policy.this.arn
}
