# Despliega la instancia EC2 para la aplicación Node.js/Nginx utilizando la AMI personalizada
resource "aws_instance" "app" {
  ami                    = var.id_ami_app
  instance_type          = var.tipo_instancia
  subnet_id              = var.id_subred_publica
  vpc_security_group_ids = [var.id_sg_app]
  key_name               = var.nombre_clave_ssh

  # Utiliza AMI pre-configurada (sin provisioners).
  # Inyecta variable de entorno para conexión a DB.

  user_data = <<-EOF
              #!/bin/bash
              exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1
              
              echo "Configurando DB_HOST a ${aws_instance.base_datos.private_ip}..."
              
              # Restart PM2 as ubuntu user with the new environment variable
              # PM2 needs to be called as the user who owns the process
              sudo -u ubuntu DB_HOST=${aws_instance.base_datos.private_ip} pm2 restart node-app --update-env
              
              echo "Reinicio de PM2 completado."
              EOF

  tags = {
    Name = "MEAN-App-Server"
  }
}

# Despliega la instancia EC2 para la base de datos MongoDB utilizando la AMI personalizada
resource "aws_instance" "base_datos" {
  ami                    = var.id_ami_db
  instance_type          = var.tipo_instancia
  subnet_id              = var.id_subred_privada
  vpc_security_group_ids = [var.id_sg_db]
  key_name               = var.nombre_clave_ssh

  # Utiliza AMI pre-configurada con MongoDB habilitado.

  tags = {
    Name = "MEAN-DB-Server"
  }
}
