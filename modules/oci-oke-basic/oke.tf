# OKE Basic: control plane gerenciado pela Oracle sem custo por hora (o Enhanced cobra).
resource "oci_containerengine_cluster" "this" {
  compartment_id     = var.compartment_id
  vcn_id             = module.network.vcn_id
  name               = var.name
  kubernetes_version = var.kubernetes_version
  type               = "BASIC_CLUSTER"

  cluster_pod_network_options {
    cni_type = "FLANNEL_OVERLAY"
  }
  endpoint_config {
    subnet_id            = oci_core_subnet.api.id
    is_public_ip_enabled = true
  }
  options {
    service_lb_subnet_ids = [oci_core_subnet.lb.id]
    kubernetes_network_config {
      pods_cidr     = var.pods_cidr
      services_cidr = var.services_cidr
    }
  }
}

resource "oci_containerengine_node_pool" "this" {
  for_each           = var.node_pools
  compartment_id     = var.compartment_id
  cluster_id         = oci_containerengine_cluster.this.id
  name               = "${var.name}-${each.key}"
  kubernetes_version = var.kubernetes_version
  node_shape         = each.value.shape
  ssh_public_key     = var.ssh_public_key

  node_shape_config {
    ocpus         = each.value.ocpus
    memory_in_gbs = each.value.memory_gbs
  }
  node_source_details {
    source_type             = "IMAGE"
    image_id                = each.value.image_id
    boot_volume_size_in_gbs = each.value.boot_volume_gbs
  }
  node_config_details {
    size = each.value.size
    placement_configs {
      availability_domain = local.ad
      subnet_id           = oci_core_subnet.nodes.id
      fault_domains       = each.value.fault_domains
    }
  }
  initial_node_labels {
    key   = "pool"
    value = each.key
  }
}
