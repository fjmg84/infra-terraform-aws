variable "project" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno (dev | prod)"
  type        = string
}

variable "region" {
  description = "Región de AWS"
  type        = string
}

variable "ecs_app_image" {
  description = "Imagen Docker para el servicio app"
  type        = string
}

variable "ecs_app_cpu" {
  description = "CPU para tarea ECS app (en unidades)"
  type        = number
}

variable "ecs_app_memory" {
  description = "Memoria para tarea ECS app (en MB)"
  type        = number
}

variable "ecs_app_desired_count" {
  description = "Cantidad deseada de instancias del servicio app"
  type        = number
}

variable "ecs_app_port" {
  description = "Puerto del contenedor app"
  type        = number
}

variable "vpc_id" {
  description = "ID de la VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs de las subnets públicas"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "IDs de las subnets privadas"
  type        = list(string)
}

variable "ecs_security_group_id" {
  description = "ID del security group de ECS"
  type        = string
}

variable "db_host_secret_arn" {
  description = "ARN del secret del host de BD"
  type        = string
}

variable "db_username_secret_arn" {
  description = "ARN del secret del usuario de BD"
  type        = string
}

variable "db_password_secret_arn" {
  description = "ARN del secret del password de BD"
  type        = string
}

variable "db_name_secret_arn" {
  description = "ARN del secret del nombre de BD"
  type        = string
}
