# Backend config para entorno DEV
# TODO: Reemplazar el nombre del bucket con tu bucket real de S3
bucket         = "express-app-terraform-state-XXXX"
key            = "dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "express-app-terraform-locks"
encrypt        = true
