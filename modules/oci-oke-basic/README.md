# Módulo `oci-oke-basic`

Cluster Kubernetes **OKE Basic** (control plane gerenciado, sem custo por hora) com sub-redes, security lists e node pools. A rede vem do módulo [`oci-network`](../oci-network). Exemplo em [`examples/oke-basic`](../../examples/oke-basic).

| Sub-rede | Tamanho | Acesso |
|---|---|---|
| API do Kubernetes | `/28`, pública | 6443 só de `api_allowed_cidrs` e dos nós. |
| Load balancers | `/24`, pública | 80/443 públicos; saída só para os NodePorts. |
| Nós | `/24`, privada | Sem IP público; saída pelo NAT. |

## Entradas

| Nome | Tipo | Padrão | Descrição |
|---|---|---|---|
| `compartment_id` | string | | OCID do compartimento. |
| `kubernetes_version` | string | | Versão do cluster e dos nós. |
| `api_allowed_cidrs` | list(string) | | Origens liberadas na API (6443). |
| `node_pools` | map(object) | | `shape`, `ocpus`, `memory_gbs`, `size`, `image_id`, `boot_volume_gbs`, `fault_domains`. |
| `name` | string | `oke` | Prefixo dos nomes. |
| `vcn_cidr` | string | `10.0.0.0/16` | CIDR da VCN. |
| `pods_cidr` / `services_cidr` | string | `10.244.0.0/16` / `10.96.0.0/16` | Redes internas do cluster. |
| `ssh_public_key` | string | `null` | Chave SSH dos nós. |

## Saídas

`cluster_id`, `vcn_id`, `subnet_ids`, `node_pool_ids`, `kubeconfig_command`.
