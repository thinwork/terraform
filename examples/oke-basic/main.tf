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

module "oke" {
  source = "../../modules/oci-oke-basic"

  compartment_id     = var.compartment_id
  name               = var.name
  kubernetes_version = var.kubernetes_version
  api_allowed_cidrs  = var.api_allowed_cidrs
  node_pools         = var.node_pools
  ssh_public_key     = var.ssh_public_key
}

output "cluster_id" { value = module.oke.cluster_id }
output "kubeconfig_command" { value = module.oke.kubeconfig_command }
