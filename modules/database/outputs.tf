output "db_endpoint" {
  description = "Point de terminaison RDS (hote:port)."
  value       = aws_db_instance.this.endpoint
}

output "db_address" {
  description = "Nom d'hote RDS."
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port PostgreSQL."
  value       = aws_db_instance.this.port
}

output "db_instance_id" {
  description = "Identifiant de l'instance RDS."
  value       = aws_db_instance.this.identifier
}

output "master_user_secret_arn" {
  description = "ARN du secret Secrets Manager contenant le mot de passe administrateur."
  value       = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}
