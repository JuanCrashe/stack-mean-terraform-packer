output "nombre_dns" {
  value       = aws_lb.principal.dns_name
  description = "Nombre DNS del Balanceador"
}
