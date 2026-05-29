output "ecs_cluster_name" {
  description = "Nombre del cluster ECS"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_id" {
  description = "ID del cluster ECS"
  value       = aws_ecs_cluster.main.id
}

output "nlb_dns_name" {
  description = "DNS del NLB"
  value       = aws_lb.app.dns_name
}

output "nlb_arn" {
  description = "ARN del NLB"
  value       = aws_lb.app.arn
}

output "target_group_arn" {
  description = "ARN del target group"
  value       = aws_lb_target_group.app.arn
}
