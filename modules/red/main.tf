# Crea la Nube Virtual Privada (VPC) principal para el entorno MEAN
resource "aws_vpc" "principal" {
  cidr_block           = var.cidr_red
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "mean-vpc"
  }
}

# Crea un Gateway de Internet para permitir acceso externo a la VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name = "mean-igw"
  }
}

# Crea la subred pública para el balanceador de carga y recursos expuestos
resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.principal.id
  cidr_block              = var.cidr_subred_publica
  map_public_ip_on_launch = true
  availability_zone       = var.zona_disponibilidad

  tags = {
    Name = "mean-subred-publica"
  }
}

# Crea la subred privada para la base de datos y servidores de aplicación
resource "aws_subnet" "privada" {
  vpc_id            = aws_vpc.principal.id
  cidr_block        = var.cidr_subred_privada
  availability_zone = var.zona_disponibilidad

  tags = {
    Name = "mean-subred-privada"
  }
}

# Reserva una IP Elástica (EIP) para el NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"
}

# Crea el NAT Gateway para permitir salida a internet desde subredes privadas
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.publica.id

  tags = {
    Name = "mean-nat-gateway"
  }
}

# Define la tabla de enrutamiento para la subred pública
resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "mean-rt-publica"
  }
}

# Define la tabla de enrutamiento para la subred privada
resource "aws_route_table" "privada" {
  vpc_id = aws_vpc.principal.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "mean-rt-privada"
  }
}

# Asocia la subred pública con su tabla de enrutamiento
resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.publica.id
}

# Asocia la subred privada con su tabla de enrutamiento
resource "aws_route_table_association" "privada" {
  subnet_id      = aws_subnet.privada.id
  route_table_id = aws_route_table.privada.id
}


