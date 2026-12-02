output "vpc_id" {
  description = "Identifiant du VPC."
  value       = module.network.vpc_id
}

output "nat_gateway_id" {
  description = "Identifiant du NAT Gateway."
  value       = module.network.nat_gateway_id
}

output "alb_dns_name" {
  description = "URL de l'application."
  value       = module.load_balancer.alb_dns_name
}

output "database_address" {
  description = "Nom d'hote RDS (non joignable depuis Internet)."
  value       = module.database.db_address
}

output "database_secret_arn" {
  description = "ARN du secret Secrets Manager du mot de passe administrateur."
  value       = module.database.master_user_secret_arn
}

output "storage_bucket_name" {
  description = "Nom du bucket S3 de stockage."
  value       = module.storage.bucket_name
}
