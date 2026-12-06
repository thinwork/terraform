variable "compartment_id" {
  description = "OCID do compartimento onde a rede é criada."
  type        = string
}

variable "name" {
  description = "Prefixo dos nomes de recursos."
  type        = string
}

variable "vcn_cidr" {
  description = "CIDR da VCN."
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_label" {
  description = "Rótulo DNS da VCN: letras e números, começando por letra, até 15 caracteres."
  type        = string
  default     = "vcn"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{0,14}$", var.dns_label))
    error_message = "dns_label: letras minúsculas e números, começando por letra, até 15 caracteres."
  }
}
