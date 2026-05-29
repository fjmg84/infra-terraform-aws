variable "environment" {
  description = "Entorno (dev | prod)"
  type        = string
}

variable "project" {
  description = "Nombre del proyecto"
  type        = string
}

variable "ecs_cluster_name" {
  description = "Nombre del cluster ECS"
  type        = string
}

variable "nlb_arn" {
  description = "ARN del NLB"
  type        = string
}

variable "db_identifier" {
  description = "Identificador de la instancia RDS"
  type        = string
}
