#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

echo "Esperando arranque..."
sleep 30

echo "Actualizando paquetes..."
sudo apt-get update -y
sudo apt-get install -y curl software-properties-common nginx
sudo apt-get upgrade -y

# Instala Node.js 20
echo "Instalando Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

echo "Configurando entorno Node..."
sudo npm install -g pm2

# Mueve archivos de aplicación
if [ -f "/tmp/app.js" ]; then
    sudo mv /tmp/app.js /home/ubuntu/app.js
fi
if [ -f "/tmp/package.json" ]; then
    sudo mv /tmp/package.json /home/ubuntu/package.json
fi

# Instala dependencias
cd /home/ubuntu
if [ -f "package.json" ]; then
    sudo npm install
else
    sudo npm init -y
    sudo npm install express mongoose body-parser
fi

# Inicia la aplicación y guarda la configuración
sudo -u ubuntu pm2 start /home/ubuntu/app.js --name node-app
sudo -u ubuntu pm2 save

# Configura inicio automático de PM2
sudo env PATH=$PATH:/usr/bin /usr/lib/node_modules/pm2/bin/pm2 startup systemd -u ubuntu --hp /home/ubuntu

# Configura Nginx
if [ -f "/tmp/nginx-node.conf" ]; then
    sudo mv /tmp/nginx-node.conf /etc/nginx/sites-available/default
    sudo systemctl enable nginx
fi

echo "Setup de AMI App completado."
