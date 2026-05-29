# API Gateway REST - punto de entrada HTTP para las solicitudes externas
resource "aws_api_gateway_rest_api" "main" {
  name        = "${var.project}-api-${var.environment}"
  description = "API Gateway principal ${var.environment}"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = {
    Environment = var.environment
  }
}

# VPC Link - conexión privada entre API Gateway y el NLB
resource "aws_api_gateway_vpc_link" "main" {
  name        = "${var.project}-vpclink-${var.environment}"
  target_arns = [var.nlb_arn]

  tags = {
    Environment = var.environment
  }
}

# Recurso comodín {proxy+} - captura cualquier ruta después de la base
resource "aws_api_gateway_resource" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  parent_id   = aws_api_gateway_rest_api.main.root_resource_id
  path_part   = "{proxy+}"
}

# Método ANY - acepta cualquier verbo HTTP (GET, POST, PUT, DELETE, etc.)
resource "aws_api_gateway_method" "proxy" {
  rest_api_id   = aws_api_gateway_rest_api.main.id
  resource_id   = aws_api_gateway_resource.proxy.id
  http_method   = "ANY"
  authorization = "NONE"
}

# Integración VPC Link - reenvía las requests al NLB a través de la red privada
resource "aws_api_gateway_integration" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  resource_id = aws_api_gateway_resource.proxy.id
  http_method = aws_api_gateway_method.proxy.http_method

  type                    = "HTTP_PROXY"
  integration_http_method = "ANY"
  connection_type         = "VPC_LINK"
  connection_id           = aws_api_gateway_vpc_link.main.id
  uri                     = "http://${var.nlb_dns_name}/{proxy}"
}

# Deployment - publica los cambios de la API
resource "aws_api_gateway_deployment" "main" {
  depends_on  = [aws_api_gateway_integration.proxy]
  rest_api_id = aws_api_gateway_rest_api.main.id

  lifecycle {
    create_before_destroy = true
  }
}

# Stage - entorno dentro de la API (dev, prod)
resource "aws_api_gateway_stage" "main" {
  stage_name    = var.environment
  rest_api_id   = aws_api_gateway_rest_api.main.id
  deployment_id = aws_api_gateway_deployment.main.id

  variables = {
    environment = var.environment
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway.arn
    format = jsonencode({
      requestId        = "$context.requestId"
      sourceIp         = "$context.identity.sourceIp"
      method           = "$context.httpMethod"
      resourcePath     = "$context.resourcePath"
      status           = "$context.status"
      responseLatency  = "$context.responseLatency"
      requestTime      = "$context.requestTime"
    })
  }

  tags = {
    Environment = var.environment
  }
}
