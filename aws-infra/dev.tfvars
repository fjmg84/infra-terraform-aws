environment = "dev"
project     = "floci"

vpc_cidr             = "10.0.0.0/16"
azs                  = ["us-east-1a"]
public_subnet_cidrs  = ["10.0.101.0/24"]
private_subnet_cidrs = ["10.0.1.0/24"]

db_instance_class    = "db.t3.medium"
db_allocated_storage = 20
db_username          = "app_user"

ecs_app_image        = "mi-app:latest"
ecs_app_cpu          = 256
ecs_app_memory       = 512
ecs_app_desired_count = 1
ecs_app_port         = 3000
