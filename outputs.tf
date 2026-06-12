output "bucket_name" {
  description = "The name of the S3 bucket we created"
  value       = aws_s3_bucket.my_first_bucket.bucket
}

output "bucket_arn" {
  description = "The ARN (unique identifier) of the bucket"
  value       = aws_s3_bucket.my_first_bucket.arn
}