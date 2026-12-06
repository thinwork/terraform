# Módulo `oci-network`

Base de rede reaproveitada pelos outros módulos: VCN com internet gateway, NAT gateway, service gateway e duas tabelas de rota.

| Tabela | Rotas | Uso |
|---|---|---|
| Pública | `0.0.0.0/0` → internet gateway | Sub-redes com IP público (API, load balancers, VPS). |
| Privada | `0.0.0.0/0` → NAT; serviços da OCI → service gateway | Sub-redes sem IP público (nós do Kubernetes). |

## Entradas

| Nome | Tipo | Padrão | Descrição |
|---|---|---|---|
| `compartment_id` | string | | OCID do compartimento. |
| `name` | string | | Prefixo dos nomes. |
| `vcn_cidr` | string | `10.0.0.0/16` | CIDR da VCN. |
| `dns_label` | string | `vcn` | Rótulo DNS (letras e números, até 15). |

## Saídas

`vcn_id`, `vcn_cidr`, `public_route_table_id`, `private_route_table_id`.

As sub-redes e as regras de acesso ficam em cada módulo, que sabe o que precisa expor.
