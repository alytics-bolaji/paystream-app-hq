# outputs.tf -- copy the bucket name into each environment's backend.tf.
output "state_bucket" {
  description = "The S3 bucket holding Terraform state (and its lock files)"
  value       = aws_s3_bucket.state.id
}

output "region" {
  description = "The region the backend lives in"
  value       = var.region
}
