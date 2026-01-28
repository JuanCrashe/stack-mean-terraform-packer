# Despliegue de Stack MEAN Multicapa en AWS con Terraform y Packer

Este proyecto implementa una infraestructura inmutable y modularizada para desplegar una aplicación MEAN (MongoDB, Express, Angular, Node.js) en AWS. Utiliza **Packer** para la creación de imágenes de máquina (AMIs) y **Terraform** para la orquestación de la infraestructura.

## 🏗️ Arquitectura

La solución despliega una arquitectura de alta disponibilidad y segura en AWS:

*   **VPC Personalizada:** Segmentada en subredes públicas y privadas en múltiples zonas de disponibilidad.
*   **Balanceador de Carga (ALB):** Distribuye el tráfico entrante a la capa de aplicación.
*   **Application Server (Capa Pública/Privada):** Instancia EC2 ejecutando Node.js y Nginx (Reverse Proxy), creada desde una AMI personalizada.
*   **Database Server (Capa Privada):** Instancia EC2 ejecutando MongoDB, aislada de internet, accesible solo desde la aplicación.
*   **Seguridad:** Security Groups configurados con principio de menor privilegio y Bastion Host implícito para gestión.

## 📂 Estructura del Proyecto

```
.
├── main.tf                 # Configuración principal y definición de recursos
├── variables.tf            # Variables globales
├── outputs.tf              # Outputs del despliegue (IPs, DNS)
├── keys.tf                 # Generación automática de claves SSH
├── modules/                # Módulos reutilizables de Terraform
│   ├── red/                # VPC, Subnets, Gateway
│   ├── seguridad/          # Security Groups
│   ├── instancias/         # EC2 (App y Mongo)
│   └── balanceador/        # ALB, Target Group
└── packer/                 # Plantillas de construcción de AMIs
    ├── aws-node-nginx.json # Template para App Server
    ├── aws-mongo.json      # Template para DB Server
    └── scripts/            # Scripts de aprovisionamiento
```

## 🚀 Requisitos Previos

*   [Terraform](https://www.terraform.io/) (v1.0+)
*   [Packer](https://www.packer.io/) (v1.7+)
*   Credenciales de AWS configuradas (`aws configure` o variables de entorno).

## 🛠️ Guía de Despliegue

### 1. Construir las Imágenes (AMIs)
Primero, generamos las imágenes inmutables con Packer. Esto instala todas las dependencias (Node, Nginx, Mongo) antes del despliegue.

```bash
cd packer
packer build aws-node-nginx.json
packer build aws-mongo.json
cd ..
```
*Nota: Este proceso puede tomar unos minutos.*

### 2. Desplegar la Infraestructura
Inicializa y aplica configuración de Terraform. Las claves SSH se generarán automáticamente.

```bash
terraform init
terraform apply -auto-approve
```

Al finalizar, obtendrás los outputs con la URL del balanceador y las IPs de las instancias.

## 🔌 Acceso y Verificación

### Aplicación Web
Accede a la URL proporcionada en el output `nombre_dns_lb` (ej. `http://mean-alb-....amazonaws.com`).

### Acceso SSH a Base de Datos (Privada)
La base de datos está en una subred privada. Para acceder, usa la llave generada `mean-stack-key.pem` y el servidor de aplicación como **Bastion Host**:

```bash
# Reemplaza con las IPs de tus outputs
ssh -i mean-stack-key.pem -J ubuntu@<IP_PUBLICA_APP> ubuntu@<IP_PRIVADA_DB>
```

Una vez dentro:
```bash
mongosh
use mean-demo
db.traces.find()
```

## 🧹 Limpieza

Para destruir todos los recursos y evitar costos:

```bash
terraform destroy -auto-approve
```

---
**Desarrollado para:** Actividad 02 - Herramientas DevOps / Maestría DevOps.
