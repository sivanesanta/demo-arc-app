output "secret_arn" {
  description = "The ARN of the secret"
  value       = aws_secretsmanager_secret.some_secret.arn
}

output "secret_string" {
  description = "The ID of the secret"
  value       = aws_secretsmanager_secret_version.secret_version.secret_string
}
