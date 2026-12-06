variable "region" {
  type    = string
  default = "sa-saopaulo-1"
}

variable "oci_profile" {
  type    = string
  default = "DEFAULT"
}

variable "compartment_id" { type = string }

variable "name" {
  type    = string
  default = "oke-exemplo"
}

variable "kubernetes_version" { type = string }

variable "api_allowed_cidrs" { type = list(string) }

variable "node_pools" {
  type = map(object({
    shape           = string
    ocpus           = number
    memory_gbs      = number
    size            = number
    image_id        = string
    boot_volume_gbs = optional(number, 50)
    fault_domains   = optional(list(string))
  }))
}

variable "ssh_public_key" {
  type    = string
  default = null
}
