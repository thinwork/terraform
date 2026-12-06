<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/banner-escuro.svg">
  <img alt="Thinwork Terraform: rede, Kubernetes e VPS de laboratório na Oracle Cloud" src="docs/img/banner-claro.svg" width="100%">
</picture>

<p align="center">
  <b>Módulos Terraform da Thinwork, extraídos de ambientes que rodam de verdade.</b><br>
  Rede, Kubernetes e VPS de laboratório na Oracle Cloud, prontos para adaptar.
</p>

<p align="center">
  <a href="#começo-rápido"><img alt="Começo rápido" src="https://img.shields.io/badge/Come%C3%A7o_r%C3%A1pido-0f766e?style=for-the-badge"></a>
  <a href="examples/vps-labs"><img alt="Caso de uso: VPS labs" src="https://img.shields.io/badge/Caso_de_uso-VPS_labs-57606a?style=for-the-badge"></a>
</p>

<p align="center">
  <a href="#arquitetura">Arquitetura</a> ·
  <a href="#módulos">Módulos</a> ·
  <a href="#casos-de-uso">Casos de uso</a> ·
  <a href="#começo-rápido">Começo rápido</a> ·
  <a href="#custos">Custos</a> ·
  <a href="#boas-práticas-e-segurança">Segurança</a> ·
  <a href="#contribua">Contribua</a>
</p>

<p align="center">
  <a href="https://github.com/thinwrok/terraform/actions/workflows/terraform.yml"><img alt="CI" src="https://github.com/thinwrok/terraform/actions/workflows/terraform.yml/badge.svg?branch=main"></a>
  <img alt="Terraform >= 1.9" src="https://img.shields.io/badge/Terraform-%3E%3D_1.9-7B42BC?logo=terraform&logoColor=white">
  <img alt="Provider oracle/oci >= 7.0" src="https://img.shields.io/badge/provider-oracle%2Foci_%3E%3D_7.0-C74634">
  <a href="LICENSE"><img alt="Licença Apache-2.0" src="https://img.shields.io/badge/licen%C3%A7a-Apache--2.0-blue"></a>
</p>

## Arquitetura

Uma base de rede comum e módulos que montam em cima dela. Cada exemplo é um caso de uso completo, que você copia e ajusta.

```mermaid
flowchart TB
  NET[oci-network<br>VCN · internet, NAT e service gateways · rotas pública e privada]
  NET --> OKE[oci-oke-basic<br>sub-redes · security lists · OKE Basic · node pools]
  NET --> VPS[oci-vps<br>sub-rede · NSG · instância · volume de dados · cloud-init]
  OKE --> EX1([examples/oke-basic<br>cluster Kubernetes])
  VPS --> EX2([examples/vps-labs<br>VPS de laboratório])
```

## Módulos

| Módulo | O que faz | Documentação |
|---|---|---|
| [`oci-network`](modules/oci-network) | VCN com gateways e tabelas de rota pública e privada. Base dos outros módulos. | [README](modules/oci-network/README.md) |
| [`oci-oke-basic`](modules/oci-oke-basic) | Cluster Kubernetes **OKE Basic** (control plane sem custo por hora) com node pools configuráveis. | [README](modules/oci-oke-basic/README.md) |
| [`oci-vps`](modules/oci-vps) | VPS Ubuntu 24.04 com NSG, volume de dados separado, Docker e firewall do sistema configurados no primeiro boot. | [README](modules/oci-vps/README.md) |

## Casos de uso

<table>
<tr>
<td width="50%" valign="top">

### [VPS de laboratório](examples/vps-labs)

Para testar bancos de dados, rodar cargas e experimentar. Ampere A1 com 4 OCPUs e 24 GB, disco de dados de 150 GB com o Docker gravando nele, stack de exemplo (PostgreSQL, MariaDB, Redis) e acesso só para quem administra. Tudo na cota Always Free.

Inclui as lições do laboratório da Thinwork: dados fora do disco de sistema, volume que sobrevive à VPS, limite de memória por container.

</td>
<td width="50%" valign="top">

### [Cluster Kubernetes](examples/oke-basic)

OKE Basic com rede completa: API restrita ao seu IP, nós em sub-rede privada com saída por NAT, load balancers públicos em 80/443 e node pool Ampere A1.

Base para Argo CD, ingress e aplicações em contêiner.

</td>
</tr>
</table>

## Começo rápido

Pré-requisitos: [Terraform](https://developer.hashicorp.com/terraform/install) 1.9 ou mais novo e a [CLI da OCI](https://docs.oracle.com/iaas/Content/API/SDKDocs/cliinstall.htm) configurada (`oci setup config`).

```bash
git clone https://github.com/thinwrok/terraform.git
cd terraform/examples/vps-labs                 # ou examples/oke-basic
cp terraform.tfvars.example terraform.tfvars   # preencha os valores
terraform init
terraform plan
terraform apply
```

## Estrutura

```text
terraform/
├── modules/
│   ├── oci-network/      VCN, gateways e rotas
│   ├── oci-oke-basic/    cluster OKE Basic e node pools
│   └── oci-vps/          VPS, NSG, volume de dados e cloud-init
├── examples/
│   ├── oke-basic/        caso de uso: cluster Kubernetes
│   └── vps-labs/         caso de uso: VPS de laboratório (+ stack Docker)
└── .github/workflows/    fmt e validate a cada pull request
```

## Custos

| Recurso | Cota Always Free da conta | Usado nos exemplos |
|---|---|---|
| Ampere A1 | 4 OCPUs e 24 GB no total | VPS labs: 4 OCPUs e 24 GB · OKE: 2 OCPUs e 12 GB |
| Block storage | 200 GB no total | VPS labs: 50 GB de sistema + 150 GB de dados |
| Control plane OKE Basic | Sem custo por hora | 1 cluster |

Os dois exemplos juntos passam da cota de A1: suba um de cada vez, ou reduza os tamanhos. A capacidade de A1 varia por região. Confira sempre o `terraform plan` antes do `apply`.

## Boas práticas e segurança

- **Nenhum segredo no Terraform.** Tudo que passa pelo Terraform vai para o estado. A autenticação usa o perfil da CLI da OCI; senhas de aplicação ficam em `.env` dentro da VPS.
- **Acesso mínimo.** SSH, API do Kubernetes e bancos só para IPs fixos em `/32`. Nós do Kubernetes sem IP público.
- **Dados protegidos.** O volume de dados da VPS tem `prevent_destroy` e só é formatado se estiver vazio.
- **Estado fora do Git.** `terraform.tfvars`, `*.tfstate` e `.env` estão no [`.gitignore`](.gitignore). Em equipe, use um backend remoto com acesso restrito.
- **Mudanças previsíveis.** Imagens fixadas ou ignoradas no ciclo de vida: um `plan` não recria nós nem a VPS por causa de uma imagem nova.

Vulnerabilidades seguem a [política de segurança](https://github.com/thinwrok/.github/blob/main/SECURITY.md), nunca por *issue* pública.

## Contribua

Novos módulos, casos de uso e correções são bem-vindos. Leia o [guia de contribuição](https://github.com/thinwrok/.github/blob/main/CONTRIBUTING.md). A CI roda em cada *pull request*; para conferir antes:

```bash
terraform fmt -recursive
terraform -chdir=examples/vps-labs init -backend=false && terraform -chdir=examples/vps-labs validate
```

Quem contribui aparece em [Contributors](https://github.com/thinwrok/terraform/graphs/contributors).

## Licença

[Apache-2.0](LICENSE).

## Sobre a Thinwork

A [Thinwork](https://thinwork.com.br) faz engenharia de software desde 2007, em São Paulo. Produtos: [dbSlice](https://dbslice.net), [gateTK](https://gatetk.com) e [ZeroDLQ](https://zerodlq.com).
