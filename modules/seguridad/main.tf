# Define el grupo de seguridad para el Balanceador de Carga, permitiendo tráfico HTTP
resource "aws_security_group" "balanceador" {
  name        = "permitir_http_lb"
  description = "Permitir trafico HTTP entrante al Balanceador"
  vpc_id      = var.id_red

  ingress {
    description = "HTTP desde la Nube Virtual Privada (VPC)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Define el grupo de seguridad para la Aplicación, permitiendo acceso desde el Balanceador
resource "aws_security_group" "app" {
  name        = "permitir_app"
  description = "Permitir HTTP desde Balanceador y SSH"
  vpc_id      = var.id_red

  ingress {
    description     = "HTTP desde Balanceador"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.balanceador.id]
  }

  ingress {
    description     = "App Node desde Balanceador"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.balanceador.id]
  }

  ingress {
    description = "SSH desde cualquier lugar" # En producción, restringe esta IP
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Define el grupo de seguridad para la Base de Datos, permitiendo acceso solo desde la App
resource "aws_security_group" "base_datos" {
  name        = "permitir_mongo"
  description = "Permitir Mongo desde App"
  vpc_id      = var.id_red

  ingress {
    description     = "Mongo desde App"
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  # Permite SSH para depuración desde App (Bastion)
  ingress {
    description     = "SSH desde App (Bastion)"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


