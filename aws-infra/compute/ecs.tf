# Cluster ECS - agrupa las tareas y servicios de contenedores
resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster-${var.environment}"

  # Habilita Container Insights (monitoreo de métricas del cluster)
  setting {
    name  = "containerInsights"
    value = var.environment == "prod" ? "enabled" : "disabled"
  }

  tags = {
    Environment = var.environment
  }
}

# Define qué tipos de cómputo puede usar el cluster (Fargate on-demand y spot)
resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name = aws_ecs_cluster.main.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  # En prod usa FARGATE (estable), en dev usa FARGATE_SPOT (más barato)
  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = var.environment == "prod" ? 1 : 0
    base              = var.environment == "prod" ? 1 : 0
  }

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = var.environment == "prod" ? 0 : 1
  }
}

# Definición de la tarea - describe el contenedor que se va a ejecutar
resource "aws_ecs_task_definition" "app" {
  family                   = "${var.project}-app-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_app_cpu
  memory                   = var.ecs_app_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name  = "app"
      image = var.ecs_app_image
      essential = true

      portMappings = [
        {
          containerPort = var.ecs_app_port
          hostPort      = var.ecs_app_port
          protocol      = "tcp"
        }
      ]

      # Variables de entorno NO sensibles
      environment = [
        { name = "ENVIRONMENT", value = var.environment },
        { name = "PORT", value = "3000" },
        { name = "DB_PORT", value = "1521" },
        { name = "DB_LOGGING", value = "true" },
      ]

      # Variables sensibles desde Secrets Manager
      secrets = [
        { name = "DB_HOST", valueFrom = var.db_host_secret_arn },
        { name = "DB_USERNAME", valueFrom = var.db_username_secret_arn },
        { name = "DB_PASSWORD", valueFrom = var.db_password_secret_arn },
        { name = "DB_NAME", valueFrom = var.db_name_secret_arn },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.project}-app-${var.environment}"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:${var.ecs_app_port}/ || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }
    }
  ])

  tags = {
    Environment = var.environment
  }
}

# Servicio ECS - mantiene N tareas corriendo y las registra en el NLB
resource "aws_ecs_service" "app" {
  name            = "${var.project}-app-${var.environment}"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.ecs_app_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  # Asociación con el NLB
  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "app"
    container_port   = var.ecs_app_port
  }

  health_check_grace_period_seconds = 60
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  tags = {
    Environment = var.environment
  }
}
