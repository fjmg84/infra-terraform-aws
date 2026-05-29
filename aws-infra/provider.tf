# Configuración global de Terraform
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.50.0"
    }
  }
}

# Configuración del proveedor AWS
# Terraform usa automáticamente las credenciales de aws configure
provider "aws" {
  region = var.region
}
