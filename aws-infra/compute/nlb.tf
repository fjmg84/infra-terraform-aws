# Network Load Balancer (NLB) - distribuye tráfico TCP entre las tareas ECS
# NLB es más rápido y simple que ALB, funciona a nivel TCP
resource "aws_lb" "app" {
  name               = "${var.project}-nlb-${var.environment}"
  internal           = false
  load_balancer_type = "network"
  subnets            = var.public_subnet_ids

  tags = {
    Name        = "${var.project}-nlb-${var.environment}"
    Environment = var.environment
  }
}

# Target group - grupo de destinos (tareas ECS) a los que el NLB envía tráfico
resource "aws_lb_target_group" "app" {
  name        = "${var.project}-tg-${var.environment}"
  port        = var.ecs_app_port
  protocol    = "TCP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  # Health check TCP (verifica que el puerto esté abierto)
  health_check {
    protocol = "TCP"
    port     = var.ecs_app_port
  }

  tags = {
    Name        = "${var.project}-tg-${var.environment}"
    Environment = var.environment
  }
}

# Listener TCP (puerto 80) - escucha tráfico entrante y lo reenvía al target group
resource "aws_lb_listener" "tcp" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
