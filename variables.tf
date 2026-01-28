variable "region_aws" {
  default = "us-east-1"
}

variable "cidr_red" {
  default = "10.0.0.0/16"
}

variable "cidr_subred_publica" {
  default = "10.0.1.0/24"
}

variable "cidr_subred_privada" {
  default = "10.0.2.0/24"
}

variable "zona_disponibilidad" {
  default = "us-east-1a"
}

variable "tipo_instancia" {
  default = "t3.micro"
}

variable "nombre_clave_ssh" {
  description = "Nombre del key-pair SSH en AWS"
  default     = "packer-nginx-node"
}
