# Caso de uso: cluster Kubernetes OKE Basic

Cluster Kubernetes gerenciado com control plane sem custo por hora e um node pool Ampere A1, a partir do módulo [`oci-oke-basic`](../../modules/oci-oke-basic).

```bash
cd examples/oke-basic
cp terraform.tfvars.example terraform.tfvars   # compartimento, versão, seu IP e imagem dos nós
terraform init
terraform apply
$(terraform output -raw kubeconfig_command)
kubectl get nodes
```

| Valor | Como obter |
|---|---|
| `compartment_id` | `oci iam compartment list` |
| `kubernetes_version` | `oci ce cluster-options get --cluster-option-id all` |
| `image_id` dos nós | `oci ce node-pool-options get --node-pool-option-id all` (imagem OKE da arquitetura do shape) |
| `api_allowed_cidrs` | O seu IP público fixo em `/32` |
