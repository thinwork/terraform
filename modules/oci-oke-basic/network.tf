data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

locals {
  ad         = data.oci_identity_availability_domains.ads.availability_domains[0].name
  api_cidr   = cidrsubnet(var.vcn_cidr, 12, 32) # /28 em uma VCN /16
  lb_cidr    = cidrsubnet(var.vcn_cidr, 8, 3)
  nodes_cidr = cidrsubnet(var.vcn_cidr, 8, 4)
  all        = "0.0.0.0/0"
}

module "network" {
  source = "../oci-network"

  compartment_id = var.compartment_id
  name           = var.name
  vcn_cidr       = var.vcn_cidr
  dns_label      = "okevcn"
}

# API do Kubernetes: 6443 só das origens permitidas e dos nós; 12250 e path MTU dos nós.
resource "oci_core_security_list" "api" {
  compartment_id = var.compartment_id
  vcn_id         = module.network.vcn_id
  display_name   = "${var.name}-sl-api"
  egress_security_rules {
    destination = local.all
    protocol    = "all"
  }
  dynamic "ingress_security_rules" {
    for_each = concat(var.api_allowed_cidrs, [local.nodes_cidr])
    content {
      source   = ingress_security_rules.value
      protocol = "6"
      tcp_options {
        min = 6443
        max = 6443
      }
    }
  }
  ingress_security_rules {
    source   = local.nodes_cidr
    protocol = "6"
    tcp_options {
      min = 12250
      max = 12250
    }
  }
  ingress_security_rules {
    source   = local.nodes_cidr
    protocol = "1"
    icmp_options {
      type = 3
      code = 4
    }
  }
}

# Nós privados, saída pelo NAT.
resource "oci_core_security_list" "nodes" {
  compartment_id = var.compartment_id
  vcn_id         = module.network.vcn_id
  display_name   = "${var.name}-sl-nodes"
  egress_security_rules {
    destination = local.all
    protocol    = "all"
  }
  ingress_security_rules { # nó-nó e pod-pod (flannel VXLAN)
    source   = local.nodes_cidr
    protocol = "all"
  }
  ingress_security_rules { # control plane -> kubelet
    source   = local.api_cidr
    protocol = "6"
  }
  ingress_security_rules { # load balancer -> NodePorts e health check do kube-proxy
    source   = local.lb_cidr
    protocol = "6"
    tcp_options {
      min = 10256
      max = 32767
    }
  }
  ingress_security_rules {
    source   = local.all
    protocol = "1"
    icmp_options {
      type = 3
      code = 4
    }
  }
}

# Load balancer público, 80/443.
resource "oci_core_security_list" "lb" {
  compartment_id = var.compartment_id
  vcn_id         = module.network.vcn_id
  display_name   = "${var.name}-sl-lb"
  egress_security_rules {
    destination = local.nodes_cidr
    protocol    = "6"
  }
  dynamic "ingress_security_rules" {
    for_each = [80, 443]
    content {
      source   = local.all
      protocol = "6"
      tcp_options {
        min = ingress_security_rules.value
        max = ingress_security_rules.value
      }
    }
  }
}

resource "oci_core_subnet" "api" {
  compartment_id    = var.compartment_id
  vcn_id            = module.network.vcn_id
  cidr_block        = local.api_cidr
  display_name      = "${var.name}-api"
  dns_label         = "okeapi"
  route_table_id    = module.network.public_route_table_id
  security_list_ids = [oci_core_security_list.api.id]
}

resource "oci_core_subnet" "lb" {
  compartment_id    = var.compartment_id
  vcn_id            = module.network.vcn_id
  cidr_block        = local.lb_cidr
  display_name      = "${var.name}-lb"
  dns_label         = "okelb"
  route_table_id    = module.network.public_route_table_id
  security_list_ids = [oci_core_security_list.lb.id]
}

resource "oci_core_subnet" "nodes" {
  compartment_id             = var.compartment_id
  vcn_id                     = module.network.vcn_id
  cidr_block                 = local.nodes_cidr
  display_name               = "${var.name}-nodes"
  dns_label                  = "okenodes"
  prohibit_public_ip_on_vnic = true
  route_table_id             = module.network.private_route_table_id
  security_list_ids          = [oci_core_security_list.nodes.id]
}
