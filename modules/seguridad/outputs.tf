output "id_sg_balanceador" {
  value       = aws_security_group.balanceador.id
  description = "ID del Security Group del Balanceador"
}

output "id_sg_app" {
  value       = aws_security_group.app.id
  description = "ID del Security Group de la Aplicación"
}

output "id_sg_db" {
  value       = aws_security_group.base_datos.id
  description = "ID del Security Group de la Base de Datos"
}
