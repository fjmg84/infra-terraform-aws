# Secrets Manager - almacena credenciales de forma segura
# Las credenciales de la BD se guardan aquí en vez de en variables de texto plano

# Host de la base de datos
resource "aws_secretsmanager_secret" "db_host" {
  name = "${var.project}-db-host-${var.environment}"
  tags = {
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_host" {
  secret_id     = aws_secretsmanager_secret.db_host.id
  secret_string = var.db_host
}

# Usuario de la base de datos
resource "aws_secretsmanager_secret" "db_username" {
  name = "${var.project}-db-username-${var.environment}"
  tags = {
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_username" {
  secret_id     = aws_secretsmanager_secret.db_username.id
  secret_string = var.db_username
}

# Password de la base de datos
resource "aws_secretsmanager_secret" "db_password" {
  name = "${var.project}-db-password-${var.environment}"
  tags = {
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password
}

# Nombre de la base de datos
resource "aws_secretsmanager_secret" "db_name" {
  name = "${var.project}-db-name-${var.environment}"
  tags = {
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_name" {
  secret_id     = aws_secretsmanager_secret.db_name.id
  secret_string = var.db_name
}
