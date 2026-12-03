# ---------- General ----------
variable "aws_region" {
  description = "Region de AWS donde se crea todo"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Prefijo para nombrar los recursos"
  type        = string
  default     = "aguafix"
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs con acceso SSH (22). GitHub Actions no tiene IP fija, por eso el default es abierto; el acceso es solo con llave."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "bucket_name" {
  description = "Nombre del bucket de S3 para las imagenes (unico a nivel mundial)"
  type        = string
}

# ---------- Docker Hub ----------
variable "docker_user" {
  description = "Usuario de Docker Hub dueño de la imagen"
  type        = string
}

variable "docker_image" {
  description = "Nombre del repositorio de la imagen en Docker Hub"
  type        = string
  default     = "aguafix"
}

# ---------- Base de datos (contenedor PostgreSQL) ----------
variable "db_name" {
  type    = string
  default = "water_leaks_db"
}

variable "db_username" {
  type    = string
  default = "aguafix"
}

variable "db_password" {
  description = "Contraseña de PostgreSQL (solo letras, numeros, _ . -)"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{8,}$", var.db_password))
    error_message = "db_password debe tener al menos 8 caracteres y solo letras, numeros, _ . -"
  }
}

# ---------- Correo (nodemailer) ----------
variable "mail_host" {
  type    = string
  default = "smtp.gmail.com"
}

variable "mail_port" {
  type    = number
  default = 587
}

variable "mail_user" {
  description = "Cuenta que envia los correos"
  type        = string
}

variable "mail_password" {
  description = "Contraseña de aplicacion de Gmail"
  type        = string
  sensitive   = true
}

variable "mail_from" {
  description = "Remitente, por ejemplo: AguaFix <correo@gmail.com>"
  type        = string
}

variable "maintenance_crew_email" {
  description = "Correo que recibe el aviso de cada reporte"
  type        = string
}

# ---------- No-IP ----------
variable "noip_username" {
  description = "Usuario de la DDNS Key de No-IP"
  type        = string
  sensitive   = true
}

variable "noip_password" {
  description = "Contraseña de la DDNS Key de No-IP"
  type        = string
  sensitive   = true
}

variable "noip_hostname" {
  description = "Hostname creado en noip.com, por ejemplo aguafix-equipo1.ddns.net"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[A-Za-z0-9.-]+$", var.noip_hostname))
    error_message = "noip_hostname solo puede tener letras, numeros, puntos y guiones."
  }
}
