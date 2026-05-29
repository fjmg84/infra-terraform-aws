variable "project" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno (dev | prod)"
  type        = string
}

variable "api_gateway_arn" {
  description = "ARN del API Gateway para asociar el WAF"
  type        = string
}
