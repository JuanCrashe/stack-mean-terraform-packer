# Genera una clave privada RSA de 4096 bits
resource "tls_private_key" "pk" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Crea el Key Pair en AWS con la clave pública generada
resource "aws_key_pair" "kp" {
  key_name   = "mean-stack-key" # Nombre de la clave en AWS
  public_key = tls_private_key.pk.public_key_openssh
}

# Guarda la clave privada en un archivo local para poder conectarse por SSH
resource "local_file" "pem_file" {
  content  = tls_private_key.pk.private_key_pem
  filename = "${path.module}/mean-stack-key.pem"

  # Asegura permisos correctos (chmod 400)
  file_permission = "0400"
}
