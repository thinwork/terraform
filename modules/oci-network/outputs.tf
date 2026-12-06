output "vcn_id" {
  description = "OCID da VCN."
  value       = oci_core_vcn.this.id
}

output "vcn_cidr" {
  description = "CIDR da VCN."
  value       = var.vcn_cidr
}

output "public_route_table_id" {
  description = "Tabela de rota pública (internet gateway)."
  value       = oci_core_route_table.public.id
}

output "private_route_table_id" {
  description = "Tabela de rota privada (NAT e service gateway)."
  value       = oci_core_route_table.private.id
}
