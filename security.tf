# =============================================================================
# Security Groups Encadenados con Principio de Menor Privilegio
# ALB (80/443) -> Backend EC2 (8080) -> RDS PostgreSQL (5432)
# =============================================================================

resource "aws_security_group" "alb" {
  name        = "secgroup-alb-vacacionalpag"
  description = "Acceso publico ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP desde Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS desde Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "secgroup-alb-vacacionalpag"
  }
}

resource "aws_security_group" "backend" {
  name        = "secgroup-backend-vacacionalpag"
  description = "Backend API solo accesible desde ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Trafico API Node.js desde ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "secgroup-backend-vacacionalpag"
  }
}

resource "aws_security_group" "db" {
  name        = "secgroup-db-vacacionalpag"
  description = "PostgreSQL accesible solo desde backend EC2"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL desde Backend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "secgroup-db-vacacionalpag"
  }
}
