output "vpc_id" {
  description = "ID de la VPC"
  value       = module.networking.vpc_id
}

output "nat_gateway_ip" {
  description = "IP pública del NAT Gateway"
  value       = module.networking.nat_gateway_ip
}

output "nlb_dns_name" {
  description = "DNS del NLB"
  value       = module.compute.nlb_dns_name
}

output "ecs_cluster_name" {
  description = "Nombre del cluster ECS"
  value       = module.compute.ecs_cluster_name
}

output "db_endpoint" {
  description = "Endpoint de RDS Oracle"
  value       = module.database.db_endpoint
  sensitive   = true
}

output "api_gateway_url" {
  description = "URL del API Gateway"
  value       = module.api_gateway.api_gateway_url
}

output "ecs_log_group" {
  description = "Log group de CloudWatch para ECS"
  value       = module.monitoring.ecs_log_group
}

output "waf_acl_arn" {
  description = "ARN del WAF Web ACL"
  value       = module.security.waf_acl_arn
}
