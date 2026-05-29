output "db_host_secret_arn" {
  description = "ARN del secret del host de BD"
  value       = aws_secretsmanager_secret.db_host.arn
}

output "db_username_secret_arn" {
  description = "ARN del secret del usuario de BD"
  value       = aws_secretsmanager_secret.db_username.arn
}

output "db_password_secret_arn" {
  description = "ARN del secret del password de BD"
  value       = aws_secretsmanager_secret.db_password.arn
}

output "db_name_secret_arn" {
  description = "ARN del secret del nombre de BD"
  value       = aws_secretsmanager_secret.db_name.arn
}
