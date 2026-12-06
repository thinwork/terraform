# Caso de uso: VPS de laboratório (labs)

Uma VPS para testar bancos de dados, rodar cargas e experimentar sem medo, na cota **Always Free** da Oracle Cloud. É o desenho que a Thinwork usa no próprio laboratório, reduzido ao que vale para qualquer equipe.

```mermaid
flowchart LR
  ADM([Quem administra<br>admin_cidrs]) -->|SSH 22<br>bancos 5432 / 3306| NSG
  subgraph OCI[Oracle Cloud]
    subgraph VCN[VCN]
      NSG{{NSG}} --> VM[VPS labs<br>Ampere A1 · 4 OCPUs · 24 GB]
    end
    VM --- BOOT[(Sistema<br>50 GB)]
    VM --- DATA[(Dados /mnt/labs<br>150 GB)]
  end
  DATA --> DOCKER[Docker data-root<br>imagens, volumes, stack]
```

## O que você recebe

| Item | Detalhe |
|---|---|
| VPS | Ubuntu 24.04, Ampere A1 com 4 OCPUs e 24 GB (máximo Always Free). |
| Disco de dados | Volume de 150 GB em `/mnt/labs`, separado do sistema. Formatado só se estiver vazio. |
| Docker | Engine e Compose instalados, gravando no disco de dados, com rotação de logs. |
| Acesso | SSH e portas dos bancos só para `admin_cidrs`, na NSG **e** no firewall do sistema. |
| Stack de exemplo | [`stack/compose.yaml`](stack/compose.yaml): PostgreSQL, MariaDB e Redis com limite de memória e healthcheck. |

## Lições do laboratório que viraram padrão

1. **Dados fora do disco de sistema.** Imagens de teste e volumes crescem rápido. Com o Docker no disco de sistema, uma rodada pesada enche a raiz e derruba tudo. Aqui o `data-root` do Docker fica no volume de dados desde o primeiro boot.
2. **O volume sobrevive à VPS.** O volume tem `prevent_destroy` e é montado por UUID com `nofail`. Recriar a instância não apaga os dados.
3. **Limite de memória por container.** Bancos disputam RAM entre si. Sem `mem_limit`, o último a subir é o primeiro a cair.
4. **Imagens fixadas.** Versão (ou digest) fixa em cada serviço deixa as rodadas reproduzíveis.
5. **Segredo só na VPS.** Senhas ficam no `.env` dentro da VPS, nunca no Terraform (que guarda tudo no estado) nem no Git.
6. **Nada exposto à internet.** SSH e bancos abertos só para o IP de quem administra.
7. **Limpeza com cuidado.** `docker system prune` apaga imagens pré-baixadas e volumes parados, que num laboratório costumam ser dados. Remova o que você sabe o que é.

## Como usar

```bash
cd examples/vps-labs
cp terraform.tfvars.example terraform.tfvars   # compartimento, chave SSH e seu IP
terraform init
terraform apply
```

O primeiro boot leva alguns minutos (atualização, volume e Docker). Acompanhe e suba a stack:

```bash
ssh ubuntu@IP_DA_VPS
sudo tail -f /var/log/vps-bootstrap.log        # termina com "== fim"
sudo mkdir -p /mnt/labs/stack && sudo chown ubuntu: /mnt/labs/stack
# copie stack/compose.yaml e stack/.env.example para /mnt/labs/stack (scp)
cd /mnt/labs/stack && cp .env.example .env && nano .env
docker compose up -d && docker compose ps
```

## Ajustes comuns

| Quero | Como |
|---|---|
| Imagens só x86 (SQL Server, Oracle) | Troque o `shape` para `VM.Standard.E5.Flex` (fora da cota Always Free). |
| Mais uma porta | Adicione em `ingress_rules`. A regra vai para a NSG e para o iptables da VPS. |
| Sem disco de dados | `data_volume_gbs = 0`. |
| Destruir tudo | Remova o `prevent_destroy` do volume em `modules/oci-vps/main.tf` e rode `terraform destroy`. **Apaga os dados.** |

## Custos

Com os valores do exemplo, a VPS fica dentro da cota Always Free da conta (4 OCPUs e 24 GB em A1, 200 GB de block storage no total), sujeita à capacidade da região. Outras VPS ou volumes na mesma conta dividem essa cota. Confira sempre o `terraform plan`.
