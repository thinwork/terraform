terraform {
  required_version = ">= 1.9"
  required_providers {
    oci = { source = "oracle/oci", version = ">= 7.0" }
  }
}

# Autenticação pelo perfil da CLI da OCI (~/.oci/config). Nada de chave neste arquivo.
provider "oci" {
  region              = var.region
  config_file_profile = var.oci_profile
}

module "labs" {
  source = "../../modules/oci-vps"

  compartment_id    = var.compartment_id
  name              = var.name
  ssh_public_key    = var.ssh_public_key
  ssh_allowed_cidrs = var.admin_cidrs

  # Ampere A1 no máximo da cota Always Free: 4 OCPUs e 24 GB.
  shape      = "VM.Standard.A1.Flex"
  ocpus      = 4
  memory_gbs = 24

  # 50 GB de sistema + 150 GB de dados = 200 GB, o total de block storage Always Free.
  boot_volume_gbs = 50
  data_volume_gbs = 150
  data_mount      = "/mnt/labs"

  # Bancos e painéis do laboratório ficam acessíveis só para quem administra.
  ingress_rules = [
    { port = 5432, cidrs = var.admin_cidrs, description = "PostgreSQL" },
    { port = 3306, cidrs = var.admin_cidrs, description = "MariaDB" },
  ]
}

output "ssh_command" { value = module.labs.ssh_command }
output "public_ip" { value = module.labs.public_ip }
