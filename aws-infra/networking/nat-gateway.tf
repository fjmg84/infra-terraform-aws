# NAT Gateway - permite que las subnets privadas accedan a internet
# Necesario para: pull de imágenes ECR, Secrets Manager, actualizaciones

# IP elástica para el NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name        = "${var.project}-nat-eip-${var.environment}"
    Environment = var.environment
  }
}

# NAT Gateway en la primera subnet pública
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name        = "${var.project}-nat-${var.environment}"
    Environment = var.environment
  }

  # Depende del Internet Gateway
  depends_on = [aws_internet_gateway.main]
}

# Tabla de rutas para subnets privadas - todo el tráfico sale por el NAT
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name        = "${var.project}-private-rt-${var.environment}"
    Environment = var.environment
  }
}

# Asocia cada subnet privada con la tabla de rutas privada
resource "aws_route_table_association" "private" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
