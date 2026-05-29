# Grupo de parámetros de Oracle (configuraciones extra del motor)
resource "aws_db_parameter_group" "oracle" {
  name        = "${var.project}-oracle-params-${var.environment}"
  family      = "oracle-se2-19"
  description = "Parameter group para Oracle 19c Standard Edition 2"

  tags = {
    Name        = "${var.project}-oracle-params-${var.environment}"
    Environment = var.environment
  }
}

# La instancia de base de datos Oracle en sí
resource "aws_db_instance" "oracle" {
  identifier = "${var.project}-oracle-${var.environment}"

  # Motor Oracle Standard Edition 2 con CDB (Container Database)
  engine         = "oracle-se2-cdb"
  engine_version = "19"
  instance_class = var.db_instance_class

  allocated_storage     = var.db_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  auto_minor_version_upgrade = true

  # Oracle usa el parámetro db_name como SID
  db_name  = replace("${var.project}${var.environment}", "-", "")
  username = var.db_username
  password = var.db_password

  vpc_security_group_ids = [var.rds_security_group_id]
  parameter_group_name   = aws_db_parameter_group.oracle.name

  backup_retention_period = var.environment == "prod" ? 7 : 1
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  multi_az            = var.environment == "prod"
  deletion_protection = var.environment == "prod"
  skip_final_snapshot = var.environment != "prod"
  copy_tags_to_snapshot = true

  tags = {
    Name        = "${var.project}-oracle-${var.environment}"
    Environment = var.environment
  }
}
