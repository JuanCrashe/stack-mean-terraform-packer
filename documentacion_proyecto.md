# Documentación del Proyecto de Despliegue MEAN Stack con Terraform y Packer

Este documento detalla la arquitectura, los componentes y las decisiones de diseño implementadas para el despliegue de una aplicación MEAN (MongoDB, Express, Angular/Node, Nginx) en AWS.


## Objetivos del Proyecto

### Objetivo General
Desarrollar una plantilla de Terraform modularizada para el despliegue automatizado de una arquitectura MEAN (MongoDB, Express, Angular, Node.js) multicapa segura y escalable en Amazon Web Services (AWS), aplicando prácticas de Infraestructura como Código (IaC) e Infraestructura Inmutable.

### Objetivos Específicos
1.  **Modularización y Reutilización (Criterio 1):** Diseñar e implementar módulos independientes para red, seguridad, cómputo y balanceo de carga, facilitando el mantenimiento y la escalabilidad del proyecto.
2.  **Seguridad en Profundidad (Criterio 1):** Configurar Grupos de Seguridad (Security Groups) estrictos que aíslen la capa de datos en subredes privadas y expongan la aplicación únicamente a través de un punto de entrada controlado.
3.  **Alta Disponibilidad y Balanceo (Criterio 2):** Integrar un Application Load Balancer (ALB) para distribuir eficientemente el tráfico entrante hacia las instancias de aplicación, mejorando la resiliencia del servicio.
4.  **Inmutabilidad con Packer:** Automatizar la creación de Imágenes de Máquina de Amazon (AMIs) pre-configuradas para los servidores de aplicación y base de datos, garantizando consistencia y reduciendo tiempos de aprovisionamiento.
5.  **Exposición de Información (Criterio 3):** Definir salidas (Outputs) claras que proporcionen los datos de conexión esenciales (DNS del balanceador, IPs) para la validación y administración de la infraestructura.

## 1. Explicación de Módulos Construidos

El proyecto se ha estructurado utilizando módulos de Terraform para garantizar la reutilización, mantenibilidad y separación de responsabilidades. A continuación se detalla cada módulo:

### Módulo: Red (`modules/red`)
**Responsabilidad:** Definir la infraestructura de red base.
**Acciones Realizadas:**
*   **VPC (Nube Virtual Privada):** Creación de una red aislada para el proyecto.
*   **Subredes:**
    *   *Pública:* Para recursos que necesitan acceso directo a internet (ej. Balanceador, NAT Gateway).
    *   *Privada:* Para recursos protegidos (ej. Servidores de Aplicación, Base de Datos).
*   **Gateways:**
    *   *Internet Gateway (IGW):* Permite el tráfico entrante/saliente a la subred pública.
    *   *NAT Gateway:* Permite que las instancias privadas accedan a internet (para actualizaciones) sin ser accesibles desde fuera.
*   **Tablas de Enrutamiento:** Configuración de rutas para dirigir el tráfico correctamente entre subredes y gateways.

### Módulo: Seguridad (`modules/seguridad`)
**Responsabilidad:** Definir las reglas de firewall (Security Groups).
**Acciones Realizadas:**
*   **SG Balanceador:** Permite tráfico HTTP (puerto 80) desde cualquier lugar (0.0.0.0/0).
*   **SG Aplicación:**
    *   Permite tráfico HTTP (puerto 80 y 3000) *únicamente* desde el Security Group del Balanceador.
    *   Permite SSH (puerto 22) para administración.
*   **SG Base de Datos:**
    *   Permite tráfico MongoDB (puerto 27017) *únicamente* desde el Security Group de la Aplicación.
    *   Permite SSH desde la Aplicación (actuando como Bastion host).

### Módulo: Instancias (`modules/instancias`)
**Responsabilidad:** Desplegar los recursos de cómputo (EC2).
**Acciones Realizadas:**
*   **Instancia App:** Despliega el servidor Node.js/Nginx utilizando una AMI pre-construida con Packer. Inyecta la IP de la base de datos mediante `user_data`.
*   **Instancia DB:** Despliega el servidor MongoDB utilizando una AMI pre-construida con Packer.
*   **Desacoplamiento:** Se eliminaron los scripts de provisión en tiempo de ejecución (`remote-exec`), delegando la configuración a la fase de construcción de la imagen (Inmutable).

### Módulo: Balanceador (`modules/balanceador`)
**Responsabilidad:** Distribuir el tráfico y exponer la aplicación.
**Acciones Realizadas:**
*   **Application Load Balancer (ALB):** Punto de entrada único para los usuarios.
*   **Target Group:** Gestiona el grupo de instancias que recibirán tráfico (Instancia App).
*   **Listener:** Escucha en el puerto 80 y redirige al Target Group.

## 2. Explicación del Template (Plantilla) Realizado

El proyecto utiliza un enfoque híbrido de **Infraestructura como Código (IaC)** e **Infraestructura Inmutable**.

### Plantillas de Packer (Imágenes de Máquina)
En lugar de configurar los servidores cada vez que se inician (lo cual es lento y propenso a errores), utilizamos Packer para crear "imágenes doradas" (AMIs).
*   **`packer/aws-node-nginx.json`**:
    *   Base: Ubuntu 22.04.
    *   Instala: Node.js, Nginx, PM2.
    *   Copia: Código fuente de la aplicación (`app.js`, `package.json`) y configuración de Nginx.
    *   Resultado: Una AMI lista para ejecutar la aplicación web.
*   **`packer/aws-mongo.json`**:
    *   Base: Ubuntu 22.04.
    *   Instala: MongoDB.
    *   Configura: Bind IP para aceptar conexiones internas.
    *   Resultado: Una AMI lista para actuar como servidor de base de datos.

### Plantilla Principal de Terraform (`main.tf`)
Actúa como el orquestador global.
*   **Descubrimiento Automático (`data "aws_ami"`):** Busca dinámicamente las AMIs más recientes creadas por Packer, eliminando la necesidad de actualizar manualmente IDs de AMIs en el código.
*   **Integración:** Conecta los módulos, pasando, por ejemplo, el ID de la VPC (salida del módulo `red`) al módulo de seguridad, o las IPs de las instancias al balanceador.

## 3. Estructura del Proyecto

A continuación se presenta la estructura de archivos y directorios del proyecto:

```text
.
├── app.js                      # Archivo principal de la aplicación Node.js
├── documentacion_proyecto.md   # Documentación detallada del proyecto
├── main.tf                     # Configuración principal de Terraform (Orquestador)
├── modules/                    # Directorio de módulos reutilizables
│   ├── balanceador/            # Módulo para el Application Load Balancer
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   ├── instancias/             # Módulo para las instancias EC2 (App y BD)
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   ├── red/                    # Módulo para la VPC, Subredes y Gateways
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   └── seguridad/              # Módulo para Grupos de Seguridad (Firewall)
│       ├── main.tf
│       ├── outputs.tf
│       └── variables.tf
├── outputs.tf                  # Outputs globales del proyecto (DNS, IPs)
├── package.json                # Definición de dependencias de la App Node.js
├── packer/                     # Directorio de plantillas de Packer
│   ├── aws-mongo.json          # Plantilla AMI para MongoDB
│   ├── aws-node-nginx.json     # Plantilla AMI para Node.js/Nginx
│   ├── nginx-node.conf         # Configuración de Nginx
│   └── scripts/                # Scripts de aprovisionamiento
│       ├── setup-app.sh        # Setup para la App
│       └── setup-mongo.sh      # Setup para Mongo
├── provider.tf                 # Configuración del proveedor AWS
├── variables.tf                # Variables globales (Región, CIDR, etc.)
└── versions.tf                 # Restricciones de versiones de Terraform/Provider
```

## 4. Justificación de las Acciones en la Plataforma

### ¿Por qué Packer e Infraestructura Inmutable?
*   **Consistencia:** Garantiza que lo que probaste es exactamente lo que se despliega. No hay "desviación de configuración" (configuration drift) por actualizaciones automáticas al iniciar la máquina.
*   **Velocidad:** El tiempo de arranque es mucho menor porque no hay que instalar software al iniciar (`apt-get install` toma tiempo); todo ya está en la imagen.
*   **Escalabilidad:** Las AMIs permiten escalar horizontalmente (Auto Scaling Groups) de manera trivial en el futuro.

### ¿Por qué Modularización en Terraform?
*   **Orden:** Separa lógicamente componentes complejos.
*   **Reusabilidad:** El módulo de red o seguridad podría usarse en otros proyectos con mínimos cambios.
*   **Claridad:** `main.tf` se convierte en un plano legible de alto nivel, ocultando la complejidad de implementación interna de cada recurso.

### ¿Por qué esta Arquitectura de Seguridad?
*   **Principio de Menor Privilegio:**
    *   La BD no tiene IP pública; es invisible desde internet.
    *   La App no acepta tráfico directo de internet, solo del Balanceador.
    *   Esto reduce drásticamente la superficie de ataque del sistema.

## 5. Explicación de Outputs (Salidas)

Los outputs en Terraform no son solo informativos; son los "conectores" esenciales que permiten el flujo de datos entre los módulos.

### Uso en Módulos (Interconexión)
Cada módulo expone (exporta) datos críticos que otros módulos necesitan para funcionar:
*   **Desde `modules/red/outputs.tf`**:
    *   `id_red` (VPC ID): Requerido por el módulo de seguridad para saber a qué red asociar las reglas.
    *   `id_subred_publica/privada`: Requerido por el módulo de instancias para saber dónde ubicar los servidores.
*   **Desde `modules/seguridad/outputs.tf`**:
    *   `id_sg_app`, `id_sg_db`: Los IDs de los Security Groups recién creados se pasan al módulo de instancias para aplicar el firewall correcto.
*   **Desde `modules/instancias/outputs.tf`**:
    *   `id_instancia_app`: El ID de la instancia de aplicación es vital para el módulo balanceador, para que sepa a qué máquina "enganchar" el tráfico.

### Uso en Raíz (Información al Usuario)
Los outputs en `outputs.tf` (raíz) tienen como función principal presentar la información final de acceso y administración:
*   **`nombre_dns_lb`**: Es la URL pública del Balanceador de Carga. Es el punto de entrada principal para acceder a la aplicación web desde internet.
*   **`ip_publica_instancia_app`**: IP pública directa de la instancia de aplicación. Útil para diagnósticos o acceso SSH (si el Security Group lo permite).
*   **`ip_privada_instancia_app`**: Dirección IP interna de la instancia de aplicación dentro de la Nube Virtual Privada (VPC).
*   **`ip_privada_instancia_db`**: Dirección IP interna de la base de datos MongoDB. Esta es la IP que la aplicación utiliza para conectarse a la base de datos.
*   **`ip_publica_nat_gateway`**: Dirección IP pública estática del NAT Gateway, utilizada por las instancias en subredes privadas para salir a internet.
