output "cluster_id" {
  description = "OCID do cluster OKE."
  value       = oci_containerengine_cluster.this.id
}

output "vcn_id" {
  description = "OCID da VCN criada."
  value       = module.network.vcn_id
}

output "subnet_ids" {
  description = "OCIDs das sub-redes (api, lb, nodes)."
  value = {
    api   = oci_core_subnet.api.id
    lb    = oci_core_subnet.lb.id
    nodes = oci_core_subnet.nodes.id
  }
}

output "node_pool_ids" {
  description = "OCIDs dos node pools por nome."
  value       = { for k, p in oci_containerengine_node_pool.this : k => p.id }
}

output "kubeconfig_command" {
  description = "Comando para gerar o kubeconfig com a CLI da OCI."
  value       = "oci ce cluster create-kubeconfig --cluster-id ${oci_containerengine_cluster.this.id} --file $HOME/.kube/config --token-version 2.0.0 --kube-endpoint PUBLIC_ENDPOINT"
}
