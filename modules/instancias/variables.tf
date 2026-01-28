variable "id_ami_app" {
  description = "ID de la AMI para la instancia de aplicación"
  type        = string
}

variable "id_ami_db" {
  description = "ID de la AMI para la instancia de base de datos"
  type        = string
}

variable "tipo_instancia" {
  description = "Tipo de instancia EC2 (ej. t2.micro, t3.micro)"
  type        = string
}

variable "id_subred_publica" {
  description = "ID de la subred pública donde se desplegará la app (si aplica)"
  type        = string
}

variable "id_subred_privada" {
  description = "ID de la subred privada para la base de datos"
  type        = string
}

variable "id_sg_app" {
  description = "ID del Security Group para la aplicación"
  type        = string
}

variable "id_sg_db" {
  description = "ID del Security Group para la base de datos"
  type        = string
}

variable "nombre_clave_ssh" {
  description = "Nombre del key pair SSH existente en AWS"
  type        = string
}
