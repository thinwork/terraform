data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_id
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

locals {
  ad           = data.oci_identity_availability_domains.ads.availability_domains[0].name
  image_id     = coalesce(var.image_id, data.oci_core_images.ubuntu.images[0].id)
  public_cidr  = cidrsubnet(var.vcn_cidr, 8, 1)
  data_device  = "/dev/oracleoci/oraclevdb"
  has_data_vol = var.data_volume_gbs > 0
}

module "network" {
  source = "../oci-network"

  compartment_id = var.compartment_id
  name           = var.name
  vcn_cidr       = var.vcn_cidr
  dns_label      = replace(var.name, "-", "")
}

# A sub-rede só libera saída; a entrada é controlada pela NSG da instância.
resource "oci_core_security_list" "public" {
  compartment_id = var.compartment_id
  vcn_id         = module.network.vcn_id
  display_name   = "${var.name}-sl-public"
  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }
  ingress_security_rules { # path MTU discovery
    source   = "0.0.0.0/0"
    protocol = "1"
    icmp_options {
      type = 3
      code = 4
    }
  }
}

resource "oci_core_subnet" "public" {
  compartment_id    = var.compartment_id
  vcn_id            = module.network.vcn_id
  cidr_block        = local.public_cidr
  display_name      = "${var.name}-public"
  dns_label         = "public"
  route_table_id    = module.network.public_route_table_id
  security_list_ids = [oci_core_security_list.public.id]
}

resource "oci_core_network_security_group" "vps" {
  compartment_id = var.compartment_id
  vcn_id         = module.network.vcn_id
  display_name   = "${var.name}-nsg"
}

locals {
  ingress = concat(
    [for c in var.ssh_allowed_cidrs : { port = 22, cidr = c, description = "SSH" }],
    flatten([for r in var.ingress_rules : [for c in r.cidrs : { port = r.port, cidr = c, description = r.description }]])
  )
}

resource "oci_core_network_security_group_security_rule" "ingress" {
  for_each                  = { for r in local.ingress : "${r.port}-${r.cidr}" => r }
  network_security_group_id = oci_core_network_security_group.vps.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = each.value.cidr
  source_type               = "CIDR_BLOCK"
  description               = each.value.description
  tcp_options {
    destination_port_range {
      min = each.value.port
      max = each.value.port
    }
  }
}

resource "oci_core_network_security_group_security_rule" "egress" {
  network_security_group_id = oci_core_network_security_group.vps.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

resource "oci_core_instance" "vps" {
  compartment_id      = var.compartment_id
  availability_domain = local.ad
  display_name        = var.name
  shape               = var.shape

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_gbs
  }

  source_details {
    source_type             = "image"
    source_id               = local.image_id
    boot_volume_size_in_gbs = var.boot_volume_gbs
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public.id
    assign_public_ip = true
    hostname_label   = replace(var.name, "-", "")
    nsg_ids          = [oci_core_network_security_group.vps.id]
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data = base64encode(templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
      hostname       = var.name
      timezone       = var.timezone
      data_device    = local.has_data_vol ? local.data_device : ""
      data_mount     = var.data_mount
      install_docker = var.install_docker
      ports          = distinct([for r in var.ingress_rules : r.port])
    }))
  }

  lifecycle {
    # Imagem mais nova ou cloud-init alterado não devem recriar a VPS (e o que roda nela).
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}

# Volume de dados separado do sistema: sobrevive à recriação da instância.
resource "oci_core_volume" "data" {
  count               = local.has_data_vol ? 1 : 0
  compartment_id      = var.compartment_id
  availability_domain = local.ad
  display_name        = "${var.name}-data"
  size_in_gbs         = var.data_volume_gbs

  lifecycle {
    prevent_destroy = true
  }
}

resource "oci_core_volume_attachment" "data" {
  count           = local.has_data_vol ? 1 : 0
  attachment_type = "paravirtualized"
  instance_id     = oci_core_instance.vps.id
  volume_id       = oci_core_volume.data[0].id
  device          = local.data_device
}
