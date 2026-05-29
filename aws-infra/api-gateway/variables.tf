variable "project" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno (dev | prod)"
  type        = string
}

variable "nlb_dns_name" {
  description = "DNS del NLB para forward de requests"
  type        = string
}

variable "nlb_arn" {
  description = "ARN del NLB para el VPC Link"
  type        = string
}
