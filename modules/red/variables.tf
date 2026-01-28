variable "cidr_red" {
  description = "Bloque CIDR para la Nube Virtual Privada (VPC)"
  type        = string
}

variable "cidr_subred_publica" {
  description = "Bloque CIDR para la subred pública"
  type        = string
}

variable "cidr_subred_privada" {
  description = "Bloque CIDR para la subred privada"
  type        = string
}

variable "zona_disponibilidad" {
  description = "Zona de Disponibilidad"
  type        = string
}
