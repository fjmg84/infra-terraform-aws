# VPC Flow Logs - auditoría de tráfico de red
# Cada paquete que entra o sale de la VPC se registra en CloudWatch

# Log group para los flow logs
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/vpc/${var.project}-flow-logs-${var.environment}"
  retention_in_days = 30

  tags = {
    Name        = "${var.project}-flow-logs-${var.environment}"
    Environment = var.environment
  }
}

# Rol de IAM para que VPC Flow Logs pueda escribir en CloudWatch
resource "aws_iam_role" "flow_logs" {
  name = "${var.project}-flow-logs-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Environment = var.environment
  }
}

# Política que permite escribir logs
resource "aws_iam_role_policy" "flow_logs" {
  name = "flow-logs-policy"
  role = aws_iam_role.flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

# Flow log de la VPC
resource "aws_flow_log" "main" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  log_destination_type = "cloud-watch-logs"
  iam_role_arn         = aws_iam_role.flow_logs.arn

  tags = {
    Name        = "${var.project}-flow-logs-${var.environment}"
    Environment = var.environment
  }
}
