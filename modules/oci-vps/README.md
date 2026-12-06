# Módulo `oci-vps`

VPS Ubuntu 24.04 na Oracle Cloud com rede própria, NSG, volume de dados separado e bootstrap por cloud-init. Usado no caso de uso [VPS de laboratório](../../examples/vps-labs).

## O que o cloud-init faz no primeiro boot

1. Define hostname e fuso, atualiza o sistema e instala utilitários.
2. Espera o volume de dados, formata **só se estiver vazio** e monta por UUID em `data_mount`.
3. Instala Docker Engine e Compose com `data-root` no volume de dados e rotação de logs.
4. Abre no iptables do sistema as portas de `ingress_rules` (as imagens Ubuntu da OCI só liberam o SSH).

Log em `/var/log/vps-bootstrap.log`; ao terminar, cria `/var/lib/vps-bootstrap.done`.

## Entradas

| Nome | Tipo | Padrão | Descrição |
|---|---|---|---|
| `compartment_id` | string | | OCID do compartimento. |
| `name` | string | | Nome da VPS e prefixo dos recursos (vira o hostname). |
| `ssh_public_key` | string | | Chave pública do usuário `ubuntu`. |
| `ssh_allowed_cidrs` | list(string) | | Origens liberadas no SSH. |
| `ingress_rules` | list(object) | `[]` | Portas TCP extras: `port`, `cidrs`, `description`. |
| `shape` | string | `VM.Standard.A1.Flex` | Shape da instância. |
| `ocpus` / `memory_gbs` | number | `4` / `24` | Tamanho da instância Flex. |
| `image_id` | string | `null` | Imagem; nulo usa a Ubuntu 24.04 mais recente do shape. |
| `boot_volume_gbs` | number | `50` | Disco de sistema. |
| `data_volume_gbs` | number | `150` | Volume de dados; `0` desliga. |
| `data_mount` | string | `/mnt/data` | Ponto de montagem do volume. |
| `install_docker` | bool | `true` | Instala Docker com `data-root` no volume. |
| `vcn_cidr` | string | `10.10.0.0/16` | CIDR da VCN. |
| `timezone` | string | `America/Sao_Paulo` | Fuso do sistema. |

## Saídas

`instance_id`, `public_ip`, `ssh_command`, `data_volume_id`, `nsg_id`.

## Proteções

- `prevent_destroy` no volume de dados: um `destroy` acidental não apaga os dados.
- `ignore_changes` na imagem e no cloud-init: uma imagem nova não recria a VPS.
