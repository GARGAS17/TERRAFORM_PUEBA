variable "aws_region" {
  description = "Región de AWS para desplegar la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "VacacionalPag"
}

variable "environment" {
  description = "Entorno de despliegue"
  type        = string
  default     = "Produccion"
}

variable "owner" {
  description = "Responsable del proyecto"
  type        = string
  default     = "Camilo-Walter"
}

variable "expiration_date" {
  description = "Fecha de expiración para control de costos"
  type        = string
  default     = "2026-11-30"
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "db_username" {
  description = "Usuario maestro de PostgreSQL RDS"
  type        = string
  default     = "course_app"
}

variable "db_password" {
  description = "Contraseña maestra de PostgreSQL RDS"
  type        = string
  default     = "PostgresSecurePass2026!"
  sensitive   = true
}

variable "jwt_secret" {
  description = "Secreto JWT para el backend"
  type        = string
  default     = "VacacionalPagSecureToken2026SuperSecret!"
  sensitive   = true
}

# Variables de Integración Multi-Cloud (GCP / Azure)
variable "gcp_vision_api_key" {
  description = "API Key para Google Cloud Vision AI"
  type        = string
  default     = ""
  sensitive   = true
}

variable "azure_vision_endpoint" {
  description = "Endpoint de Azure Cognitive Services"
  type        = string
  default     = ""
}

variable "azure_vision_key" {
  description = "API Key de Azure Cognitive Services"
  type        = string
  default     = ""
  sensitive   = true
}
