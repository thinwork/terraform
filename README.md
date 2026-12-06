<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/banner-escuro.svg">
  <img alt="Thinwork Terraform: infraestrutura como código para a Oracle Cloud" src="docs/img/banner-claro.svg" width="100%">
</picture>

<p align="center">
  <b>Módulos Terraform da Thinwork, extraídos de ambientes que rodam de verdade.</b><br>
  Para quem quer subir infraestrutura na Oracle Cloud sem começar do zero.
</p>

<p align="center">
  <a href="#começo-rápido"><img alt="Começo rápido" src="https://img.shields.io/badge/Come%C3%A7o_r%C3%A1pido-0f766e?style=for-the-badge"></a>
  <a href="mailto:contato@thinwork.com.br?subject=Terraform"><img alt="Falar com a Thinwork" src="https://img.shields.io/badge/Falar_com_a_Thinwork-57606a?style=for-the-badge"></a>
</p>

<p align="center">
  <a href="#módulos">Módulos</a> ·
  <a href="#começo-rápido">Começo rápido</a> ·
  <a href="#o-que-é-criado">O que é criado</a> ·
  <a href="#segurança">Segurança</a> ·
  <a href="#contribua">Contribua</a>
</p>

<p align="center">
  <img alt="Terraform >= 1.9" src="https://img.shields.io/badge/Terraform-%3E%3D_1.9-7B42BC?logo=terraform&logoColor=white">
  <img alt="Provider oracle/oci >= 7.0" src="https://img.shields.io/badge/provider-oracle%2Foci_%3E%3D_7.0-C74634">
  <a href="LICENSE"><img alt="Licença Apache-2.0" src="https://img.shields.io/badge/licen%C3%A7a-Apache--2.0-blue"></a>
</p>

## Módulos

| Módulo | O que faz | Exemplo |
|---|---|---|
| [`oci-oke-basic`](modules/oci-oke-basic) | Rede completa e cluster Kubernetes **OKE Basic** (control plane sem custo por hora) com node pools configuráveis. | [`examples/oke-basic`](examples/oke-basic) |

## Começo rápido

Pré-requisitos: [Terraform](https://developer.hashicorp.com/terraform/install) 1.9 ou mais novo e a [CLI da OCI](https://docs.oracle.com/iaas/Content/API/SDKDocs/cliinstall.htm) configurada (`oci setup config`).

```bash
git clone https://github.com/thinwrok/terraform.git
cd terraform/examples/oke-basic
cp terraform.tfvars.example terraform.tfvars   # preencha compartimento, versão, IP e imagem
terraform init
terraform plan
terraform apply
```

Depois do `apply`, gere o kubeconfig com o comando que o Terraform mostra em `kubeconfig_command` e teste com `kubectl get nodes`.

Para descobrir os valores do `terraform.tfvars`:

| Valor | Como obter |
|---|---|
| `compartment_id` | Console da OCI → Identity → Compartments, ou `oci iam compartment list` |
| `kubernetes_version` | `oci ce cluster-options get --cluster-option-id all` |
| `image_id` dos nós | `oci ce node-pool-options get --node-pool-option-id all` (escolha uma imagem OKE da arquitetura do shape) |
| `api_allowed_cidrs` | O seu IP público fixo em `/32` |

## O que é criado

```mermaid
flowchart LR
  OP([Quem opera<br>api_allowed_cidrs]) -->|6443| API
  USU([Usuários]) -->|80/443| LB
  subgraph VCN[VCN]
    API[Sub-rede pública<br>API do Kubernetes]
    LB[Sub-rede pública<br>Load balancers]
    NOS[Sub-rede privada<br>Nós do OKE]
  end
  LB --> NOS
  API --> NOS
  NOS -->|saída| NAT[NAT gateway]
  NOS -->|serviços OCI| SGW[Service gateway]
```

| Recurso | Detalhe |
|---|---|
| VCN | Internet gateway, NAT gateway e service gateway, com tabelas de rota pública e privada. |
| Sub-redes | API do Kubernetes (`/28`), load balancers (`/24`, pública) e nós (`/24`, privada, sem IP público). |
| Security lists | 6443 só das origens permitidas; NodePorts só a partir dos load balancers; 80/443 públicos nos load balancers. |
| Cluster | OKE `BASIC_CLUSTER`, CNI flannel, endpoint público restrito pelas security lists. |
| Node pools | Um ou mais, por shape, OCPUs, memória e quantidade. Imagem fixa para que o `plan` não recrie os nós. |

Os CIDRs das sub-redes são derivados de `vcn_cidr` (padrão `10.0.0.0/16`). Todas as variáveis estão descritas em [`variables.tf`](modules/oci-oke-basic/variables.tf).

## Custos

O control plane do **OKE Basic** não tem custo por hora. Os nós, volumes e load balancers seguem a tabela da OCI. O exemplo usa **Ampere A1**, que cabe na cota *Always Free* da conta (4 OCPUs e 24 GB no total), sujeita à capacidade disponível na região. Confira sempre o `terraform plan` antes do `apply`.

## Segurança

- **Nenhum segredo no Terraform.** Tudo que passa pelo Terraform vai para o arquivo de estado. A autenticação usa o perfil da CLI da OCI (`~/.oci/config`).
- `terraform.tfvars` e `*.tfstate` ficam fora do Git pelo [`.gitignore`](.gitignore). Em equipe, guarde o estado em um backend remoto com acesso restrito.
- Restrinja `api_allowed_cidrs` a IPs fixos em `/32`. Evite `0.0.0.0/0`.

Vulnerabilidades seguem a [política de segurança](https://github.com/thinwrok/.github/blob/main/SECURITY.md), nunca por *issue* pública.

## Contribua

Novos módulos, exemplos para outros cenários e correções são bem-vindos. Leia o [guia de contribuição](https://github.com/thinwrok/.github/blob/main/CONTRIBUTING.md) e rode antes do *pull request*:

```bash
terraform fmt -recursive
terraform validate
```

Quem contribui aparece em [Contributors](https://github.com/thinwrok/terraform/graphs/contributors).

## Licença

[Apache-2.0](LICENSE).

## Sobre a Thinwork

A [Thinwork](https://thinwork.com.br) faz engenharia de software desde 2007, em São Paulo. Produtos: [dbSlice](https://dbslice.net), [gateTK](https://gatetk.com) e [ZeroDLQ](https://zerodlq.com).
