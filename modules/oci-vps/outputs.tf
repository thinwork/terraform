output "instance_id" {
  description = "OCID da instância."
  value       = oci_core_instance.vps.id
}

output "public_ip" {
  description = "IP público da VPS."
  value       = oci_core_instance.vps.public_ip
}

output "ssh_command" {
  description = "Comando para acessar a VPS."
  value       = "ssh ubuntu@${oci_core_instance.vps.public_ip}"
}

output "data_volume_id" {
  description = "OCID do volume de dados (nulo se data_volume_gbs = 0)."
  value       = try(oci_core_volume.data[0].id, null)
}

output "nsg_id" {
  description = "OCID da NSG da instância, para regras extras."
  value       = oci_core_network_security_group.vps.id
}
