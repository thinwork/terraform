# Só identificadores e dados públicos. Segredo nenhum entra aqui: tudo que passa pelo Terraform vai para o estado.

variable "compartment_id" {
  description = "OCID do compartimento onde a rede e o cluster são criados."
  type        = string
}

variable "name" {
  description = "Prefixo dos nomes de recursos."
  type        = string
  default     = "oke"
}

variable "kubernetes_version" {
  description = "Versão do Kubernetes do cluster e dos node pools (ex.: v1.33.1). Liste as disponíveis com `oci ce cluster-options get --cluster-option-id all`."
  type        = string
}

variable "vcn_cidr" {
  description = "CIDR da VCN. As sub-redes são derivadas dele."
  type        = string
  default     = "10.0.0.0/16"
}

variable "api_allowed_cidrs" {
  description = "Origens que podem chegar à API do Kubernetes (6443), ex.: o IP fixo de quem opera o cluster em /32."
  type        = list(string)
}

variable "pods_cidr" {
  description = "CIDR dos pods (flannel). Não pode sobrepor a VCN."
  type        = string
  default     = "10.244.0.0/16"
}

variable "services_cidr" {
  description = "CIDR dos services do Kubernetes. Não pode sobrepor a VCN."
  type        = string
  default     = "10.96.0.0/16"
}

variable "node_pools" {
  description = "Node pools por nome. image_id fixo evita que cada plan recrie os nós."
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
  description = "Chave pública SSH dos nós (opcional)."
  type        = string
  default     = null
}
