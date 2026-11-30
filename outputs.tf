output "vpc_id" {
  description = "ID de la VPC creada"
  value       = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "DNS público del Application Load Balancer para el Backend"
  value       = aws_lb.backend.dns_name
}

output "api_endpoint" {
  description = "URL base del Backend API"
  value       = "http://${aws_lb.backend.dns_name}"
}

output "frontend_s3_bucket" {
  description = "Nombre del bucket S3 para alojar el Frontend SPA"
  value       = data.aws_s3_bucket.frontend.id
}

output "frontend_website_url" {
  description = "URL del sitio web estático en S3 para el Frontend"
  value       = "http://${data.aws_s3_bucket.frontend.website_endpoint}"
}

output "uploads_s3_bucket" {
  description = "Bucket S3 privado para almacenamiento de comprobantes de pago"
  value       = data.aws_s3_bucket.uploads.id
}

output "rds_endpoint" {
  description = "Endpoint de conexión de PostgreSQL RDS Multi-AZ"
  value       = aws_db_instance.postgres.endpoint
}
