output "id_red" {
  value       = aws_vpc.principal.id
  description = "ID de la VPC"
}

output "id_subred_publica" {
  value       = aws_subnet.publica.id
  description = "ID de la Subred Pública"
}

output "id_subred_privada" {
  value       = aws_subnet.privada.id
  description = "ID de la Subred Privada"
}

output "ip_nat_gateway" {
  value       = aws_eip.nat.public_ip
  description = "IP del NAT Gateway"
}
