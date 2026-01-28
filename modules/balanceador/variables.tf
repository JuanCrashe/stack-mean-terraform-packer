variable "id_red" {
  description = "ID de la VPC para el Target Group"
  type        = string
}

variable "subredes" {
  description = "Lista de IDs de subredes públicas para el Balanceador (requiere min. 2 AZs)"
  type        = list(string)
}

variable "id_sg_balanceador" {
  description = "ID del Security Group asignado al Balanceador"
  type        = string
}

variable "id_instancia_app" {
  description = "ID de la instancia de aplicación para registrar en el Target Group"
  type        = string
}
