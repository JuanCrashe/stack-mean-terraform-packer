

# 1. Configura la Red
module "red" {
  source              = "./modules/red"
  cidr_red            = var.cidr_red
  cidr_subred_publica = var.cidr_subred_publica
  cidr_subred_privada = var.cidr_subred_privada
  zona_disponibilidad = var.zona_disponibilidad
}

# Define subredes secundarias para el Balanceador de Carga (requiere 2 zonas)
# Define subredes secundarias para el Balanceador de Carga (requiere 2 zonas)
# Crea una subred pública adicional requerida por el Application Load Balancer para alta disponibilidad
resource "aws_subnet" "publica_secundaria" {
  vpc_id                  = module.red.id_red
  cidr_block              = "10.0.100.0/24"
  availability_zone       = "${var.region_aws}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "mean-subred-publica-secundaria"
  }
}

# 2. Configura la Seguridad
module "seguridad" {
  source = "./modules/seguridad"
  id_red = module.red.id_red
}

# Busca la AMI más reciente para la Aplicación
data "aws_ami" "app" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["packer-node-nginx-app-*"]
  }
}

# Busca la AMI más reciente para MongoDB
data "aws_ami" "db" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["packer-mongo-*"]
  }
}

# 3. Configura las Instancias (Cómputo)
module "instancias" {
  source            = "./modules/instancias"
  id_ami_app        = data.aws_ami.app.id
  id_ami_db         = data.aws_ami.db.id
  tipo_instancia    = var.tipo_instancia
  id_subred_publica = module.red.id_subred_publica
  id_subred_privada = module.red.id_subred_privada
  id_sg_app         = module.seguridad.id_sg_app
  id_sg_db          = module.seguridad.id_sg_db
  nombre_clave_ssh  = aws_key_pair.kp.key_name
}

# 4. Configura el Balanceador de Carga
module "balanceador" {
  source            = "./modules/balanceador"
  id_red            = module.red.id_red
  subredes          = [module.red.id_subred_publica, aws_subnet.publica_secundaria.id]
  id_sg_balanceador = module.seguridad.id_sg_balanceador
  id_instancia_app  = module.instancias.id_instancia_app
}
