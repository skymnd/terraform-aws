output "json" {
  description = "Rendered bucket policy."
  value       = data.aws_iam_policy_document.this.json
}
