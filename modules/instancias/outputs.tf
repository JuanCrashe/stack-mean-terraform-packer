output "ip_publica_app" {
  value       = aws_instance.app.public_ip
  description = "IP Pública de la Instancia de Aplicación"
}

output "ip_privada_app" {
  value       = aws_instance.app.private_ip
  description = "IP Privada de la Instancia de Aplicación"
}

output "ip_privada_db" {
  value       = aws_instance.base_datos.private_ip
  description = "IP Privada de la Instancia de Base de Datos"
}

output "id_instancia_app" {
  value       = aws_instance.app.id
  description = "ID de la Instancia de Aplicación"
}
