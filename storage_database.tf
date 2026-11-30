# =============================================================================
# Almacenamiento: S3 para Frontend SPA y S3 Privado para Comprobantes
# =============================================================================

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. Bucket para Frontend Web (SPA)
resource "aws_s3_bucket" "frontend" {
  bucket        = "vacacionalpag-frontend-${random_string.suffix.result}"
  force_destroy = true

  tags = {
    Name = "vacacionalpag-frontend"
  }
}

resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "frontend" {
  bucket     = aws_s3_bucket.frontend.id
  depends_on = [aws_s3_bucket_public_access_block.frontend]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })
}

# 2. Bucket Privado para Comprobantes de Pago
resource "aws_s3_bucket" "uploads" {
  bucket        = "vacacionalpag-uploads-${random_string.suffix.result}"
  force_destroy = true

  tags = {
    Name = "vacacionalpag-uploads"
  }
}

resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 3. Base de Datos Amazon RDS PostgreSQL Multi-AZ
resource "aws_db_subnet_group" "db" {
  name       = "vacacionalpag-db-subnets"
  subnet_ids = [aws_subnet.private_db_a.id, aws_subnet.private_db_b.id]

  tags = {
    Name = "vacacionalpag-db-subnet-group"
  }
}

resource "aws_db_instance" "postgres" {
  identifier             = "vacacionalpag-pg-multiaz"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "course_ecommerce_db"
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  multi_az               = true
  publicly_accessible    = false
  skip_final_snapshot    = true
  backup_retention_period = 1

  tags = {
    Name = "vacacionalpag-rds-multiaz"
  }
}

# 4. Grupo de Logs CloudWatch
resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/vacacionalpag/backend"
  retention_in_days = 7

  tags = {
    Name = "vacacionalpag-cloudwatch-logs"
  }
}
