# outputs.tf -- the secret's name and ARN (not its value).
output "secret_name" {
  description = "The secret's name, used by the ExternalSecret's remoteRef key"
  value       = aws_secretsmanager_secret.db.name
}

output "secret_arn" {
  description = "The secret's ARN, for an IAM policy that grants read access"
  value       = aws_secretsmanager_secret.db.arn
}
