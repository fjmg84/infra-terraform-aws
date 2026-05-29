# Guía de despliegue: Express.js en AWS con Terraform

## Arquitectura

```
Internet
  │
  ▼
API Gateway (REST) ──── WAF (protección)
  │
  ▼ (VPC Link)
NLB (Network Load Balancer)
  │
  ▼
ECS Fargate (contenedores Express) ←── NAT Gateway (salida a internet)
  │
  ▼
RDS Oracle (base de datos)
```

### Componentes desplegados

| Componente | Descripción |
|------------|-------------|
| VPC | Red privada con subnets públicas y privadas |
| NLB | Load balancer TCP para distribuir tráfico |
| NAT Gateway | Permite que subnets privadas accedan a internet |
| ECS Fargate | Contenedores Docker serverless |
| RDS Oracle | Base de datos administrada (Oracle 19c SE2) |
| API Gateway | Punto de entrada HTTP para la app |
| WAF | Firewall web contra ataques |
| Secrets Manager | Credenciales de BD de forma segura |
| NACLs | Firewall a nivel de subnet |
| VPC Flow Logs | Auditoría de tráfico de red |
| CloudWatch | Logs y alarmas de monitoreo |

---

## Estructura de archivos

```
floci/aws-infra/
├── api-gateway/          API Gateway + VPC Link
├── compute/              ECS + NLB + IAM
├── database/             RDS Oracle (19c SE2)
├── environments/         Configs de backend y tfvars
├── monitoring/           CloudWatch logs y alarmas
├── networking/           VPC + subnets + security groups + NACLs + Flow Logs + NAT Gateway
├── secrets/              Secrets Manager para credenciales BD
├── security/             WAF
├── main.tf               Wiring de módulos
├── provider.tf           Configuración de AWS
├── variables.tf          Variables globales
└── outputs.tf            Outputs de la infra
```

---

## Prerrequisitos

- Cuenta de AWS
- Terraform >= 1.10 instalado
- AWS CLI configurado

---

## Paso 1: Configurar credenciales AWS

**NO uses credenciales hardcodeadas en provider.tf.** La forma correcta es configurar AWS CLI con un profile:

```bash
aws configure --profile tu-profile
# AWS Access Key ID: tu-access-key
# AWS Secret Access Key: tu-secret-key
# Default region name: us-east-1
# Default output format: json
```

Luego Terraform usa automáticamente esas credenciales.

Si preferís variables de entorno:

```bash
export AWS_ACCESS_KEY_ID="tu_access_key"
export AWS_SECRET_ACCESS_KEY="tu_secret_key"
export AWS_DEFAULT_REGION="us-east-1"
```

### Password de la base de datos

La contraseña **NUNCA** se guarda en archivos. Se pasa por variable de entorno:

```bash
export TF_VAR_db_password="tu_password_seguro"
```

Terraform la almacena automáticamente en Secrets Manager y la app la lee al arrancar.

---

## Paso 2: Crear backend S3 + DynamoDB

Terraform necesita un bucket S3 para guardar el state y una tabla DynamoDB para locks.

```bash
# Crear bucket S3 (el nombre debe ser único global)
BUCKET="express-app-terraform-state-$(openssl rand -hex 4)"
aws s3api create-bucket --bucket $BUCKET --region us-east-1
aws s3api put-bucket-versioning --bucket $BUCKET --versioning-configuration Status=Enabled

# Crear tabla DynamoDB
aws dynamodb create-table \
  --table-name express-app-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### Actualizar backend configs

Reemplazar `XXXX` en los archivos:
- `environments/dev-backend.hcl`
- `environments/prod-backend.hcl`

```hcl
bucket         = "express-app-terraform-state-TU_BUCKET"
key            = "dev/terraform.tfstate"   # o "prod/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "express-app-terraform-locks"
encrypt        = true
```

---

## Paso 3: Inicializar Terraform

```bash
cd floci/aws-infra

# Init para dev
terraform init -backend-config=environments/dev-backend.hcl

# Validar configuración
terraform validate

# Ver qué va a crear
terraform plan -var-file=dev.tfvars
```

---

## Paso 4: Desplegar infraestructura

```bash
# Aplicar (crea todos los recursos)
terraform apply -var-file=dev.tfvars

# Ver outputs
terraform output
```

---

## Paso 5: Verificar

```bash
# Verificar ECS
aws ecs list-clusters
aws ecs list-services --cluster express-app-cluster-dev

# Verificar RDS
aws rds describe-db-instances --db-instance-identifier express-app-oracle-dev

# Verificar NLB
aws elbv2 describe-load-balancers

# Verificar NAT Gateway
aws ec2 describe-nat-gateways --filter Name=vpc-id,Values=$(terraform output -raw vpc_id)

# Verificar API Gateway
aws apigateway get-rest-apis

# Verificar WAF
aws wafv2 list-web-acls --scope REGIONAL

# Verificar VPC Flow Logs
aws logs describe-log-groups --log-group-name-prefix /vpc/express-app-flow-logs
```

---

## Paso 6: Deploy de la aplicación (cuando tengas ECR)

```bash
# Reemplazar <AWS_ACCOUNT_ID> con tu ID de cuenta real
AWS_ACCOUNT_ID="<AWS_ACCOUNT_ID>"

# 1. Login a ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com

# 2. Build y push de la imagen
docker build -t express/type:latest .
docker tag express/type:latest ${AWS_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/express/type:latest
docker push ${AWS_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/express/type:latest

# 3. Actualizar ECS con la nueva imagen
aws ecs update-service \
  --cluster express-app-cluster-dev \
  --service express-app-app-dev \
  --force-new-deployment \
  --region us-east-1
```

---

## Comandos útiles

```bash
# Ver estado actual
terraform state list

# Ver un recurso específico
terraform state show module.compute.aws_ecs_service.app

# Destruir todo (cuidado)
terraform destroy -var-file=dev.tfvars

# Cambiar de entorno (IMPORTANTE: usar -reconfigure)
terraform init -reconfigure -backend-config=environments/prod-backend.hcl
terraform plan -var-file=prod.tfvars
```

> **Importante:** Al cambiar de entorno, siempre usá `-reconfigure` para evitar colisiones de state entre dev y prod.
