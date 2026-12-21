output "id" {
  description = "Bucket name."
  value       = aws_s3_bucket.this.id

  # Anything that uses the bucket (such as a bucket policy) waits for the public access block.
  depends_on = [aws_s3_bucket_public_access_block.this]
}

output "arn" {
  description = "Bucket ARN."
  value       = aws_s3_bucket.this.arn
}

output "region" {
  description = "Region the bucket lives in."
  value       = aws_s3_bucket.this.region
}
