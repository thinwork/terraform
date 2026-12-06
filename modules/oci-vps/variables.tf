# Só identificadores e dados públicos. Segredo nenhum entra aqui: tudo que passa pelo Terraform vai para o estado.

variable "compartment_id" {
  description = "OCID do compartimento."
  type        = string
}

variable "name" {
  description = "Nome da VPS e prefixo dos recursos. Vira o hostname."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,14}$", var.name))
    error_message = "name: letras minúsculas, números e hífen, começando por letra, até 15 caracteres."
  }
}

variable "vcn_cidr" {
  description = "CIDR da VCN criada para a VPS."
  type        = string
  default     = "10.10.0.0/16"
}

variable "shape" {
  description = "Shape da instância. VM.Standard.A1.Flex (ARM) cabe na cota Always Free."
  type        = string
  default     = "VM.Standard.A1.Flex"
}

variable "ocpus" {
  description = "OCPUs da instância Flex."
  type        = number
  default     = 4
}

variable "memory_gbs" {
  description = "Memória em GB da instância Flex."
  type        = number
  default     = 24
}

variable "image_id" {
  description = "OCID da imagem. Se nulo, usa a Ubuntu 24.04 mais recente compatível com o shape."
  type        = string
  default     = null
}

variable "boot_volume_gbs" {
  description = "Tamanho do disco de sistema em GB."
  type        = number
  default     = 50
}

variable "data_volume_gbs" {
  description = "Tamanho do volume de dados em GB, montado em data_mount. 0 desliga o volume."
  type        = number
  default     = 150
}

variable "data_mount" {
  description = "Onde o volume de dados é montado. O Docker grava nele (data-root), não no disco de sistema."
  type        = string
  default     = "/mnt/data"
}

variable "ssh_public_key" {
  description = "Chave pública SSH do usuário ubuntu."
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "Origens que podem acessar o SSH (22), ex.: o IP fixo de quem administra em /32."
  type        = list(string)
}

variable "ingress_rules" {
  description = "Portas TCP extras abertas na NSG e no firewall do sistema."
  type = list(object({
    port        = number
    cidrs       = list(string)
    description = string
  }))
  default = []
}

variable "install_docker" {
  description = "Instala Docker Engine e Compose (pacotes do Ubuntu) com data-root no volume de dados."
  type        = bool
  default     = true
}

variable "timezone" {
  description = "Fuso horário do sistema."
  type        = string
  default     = "America/Sao_Paulo"
}
