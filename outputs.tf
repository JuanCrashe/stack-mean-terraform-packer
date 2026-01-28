output "ip_publica_instancia_app" {
  description = "IP Publica de la Instancia de Aplicacion"
  value       = module.instancias.ip_publica_app
}

output "ip_privada_instancia_app" {
  description = "IP Privada de la Instancia de Aplicacion"
  value       = module.instancias.ip_privada_app
}

output "ip_privada_instancia_db" {
  description = "IP Privada de la Instancia de Base de Datos"
  value       = module.instancias.ip_privada_db
}

output "nombre_dns_lb" {
  description = "Nombre DNS del Balanceador de Carga"
  value       = module.balanceador.nombre_dns
}

output "ip_publica_nat_gateway" {
  description = "IP Publica del NAT Gateway"
  value       = module.red.ip_nat_gateway
}
