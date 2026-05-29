# Security Group del NLB - controla tráfico hacia el balanceador
resource "aws_security_group" "nlb" {
  name        = "${var.project}-nlb-sg-${var.environment}"
  description = "Security Group para NLB"
  vpc_id      = aws_vpc.main.id

  # Entrada: HTTP desde internet
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Salida: permite todo el tráfico saliente
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-nlb-sg-${var.environment}"
    Environment = var.environment
  }
}

# Security Group de ECS - controla tráfico hacia las tareas del contenedor
resource "aws_security_group" "ecs" {
  name        = "${var.project}-ecs-sg-${var.environment}"
  description = "Security Group para ECS tasks"
  vpc_id      = aws_vpc.main.id

  # Entrada: solo permite tráfico del NLB (puerto de la app)
  ingress {
    description = "Traffic from NLB"
    from_port   = var.ecs_app_port
    to_port     = var.ecs_app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Salida: permite todo el tráfico saliente
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-ecs-sg-${var.environment}"
    Environment = var.environment
  }
}

# Security Group de RDS - controla tráfico hacia la base de datos
resource "aws_security_group" "rds" {
  name        = "${var.project}-rds-sg-${var.environment}"
  description = "Security Group para RDS"
  vpc_id      = aws_vpc.main.id

  # Entrada: solo permite Oracle (puerto 1521) desde ECS
  ingress {
    description     = "Oracle from ECS"
    from_port       = 1521
    to_port         = 1521
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  # Salida: permite todo el tráfico saliente
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-rds-sg-${var.environment}"
    Environment = var.environment
  }
}
