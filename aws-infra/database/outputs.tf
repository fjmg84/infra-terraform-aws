output "db_endpoint" {
  description = "Endpoint de RDS Oracle"
  value       = aws_db_instance.oracle.endpoint
}

output "db_address" {
  description = "Hostname de RDS Oracle"
  value       = aws_db_instance.oracle.address
}

output "db_name" {
  description = "Nombre de la base de datos"
  value       = aws_db_instance.oracle.db_name
}

output "db_arn" {
  description = "ARN de RDS Oracle"
  value       = aws_db_instance.oracle.arn
}

output "db_instance_identifier" {
  description = "Identificador de RDS Oracle"
  value       = aws_db_instance.oracle.identifier
}
