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
  default = "labs"
}

variable "ssh_public_key" { type = string }

variable "admin_cidrs" {
  description = "IPs fixos de quem administra o laboratório, em /32."
  type        = list(string)
}
