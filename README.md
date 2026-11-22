# Uptime Monitor — Infra (Terraform)

Provisiona toda a infraestrutura do projeto sem nenhum clique manual nos consoles:

- **[Neon](https://neon.tech)** — Postgres serverless (plano gratuito)
- **[Render](https://render.com)** — hospeda o backend NestJS a partir do `Dockerfile` do repositório
- **[Vercel](https://vercel.com)** — hospeda o frontend Next.js

## Pré-requisitos

- Terraform >= 1.9
- Conta + API token em cada um dos 3 provedores acima
- Os repositórios `uptime-monitor-backend` e `uptime-monitor-frontend` já no GitHub (Render e Vercel puxam o deploy via Git)

## Uso

**Nunca** coloque segredos em `terraform.tfvars` versionado. Prefira variáveis de ambiente `TF_VAR_*`, que não tocam o disco fora do state do Terraform:

```bash
export TF_VAR_vercel_api_token="..."
export TF_VAR_render_api_key="..."
export TF_VAR_render_owner_id="..."
export TF_VAR_neon_api_key="..."

terraform init
terraform plan \
  -var="github_repo_frontend=seu-usuario/uptime-monitor-frontend" \
  -var="github_repo_backend=seu-usuario/uptime-monitor-backend"
terraform apply
```

Se preferir um arquivo (mais prático pra iterar), copie `terraform.tfvars.example` para `terraform.tfvars` — ele já está no `.gitignore`.

## Segurança

- **Nenhum segredo hardcoded**: todas as credenciais (`vercel_api_token`, `render_api_key`, `neon_api_key`, etc.) são `variable` marcadas `sensitive = true`, sem valores padrão — o Terraform recusa aplicar sem que sejam fornecidas explicitamente
- **`JWT_SECRET` gerado em tempo de apply** via `random_password` (64 caracteres), nunca escrito manualmente em lugar nenhum
- **`.gitignore` cobre**: `*.tfstate` (contém segredos em texto plano), `.terraform/` (binários de provider), `*.tfvars` (exceto o `.example`) — apenas `.terraform.lock.hcl` é versionado, como é prática padrão (pinagem de versão de provider, análogo a um lockfile de npm)
- **State remoto recomendado**: o `terraform { backend }` em `versions.tf` vem comentado como exemplo — para uso além de solo/local, configure um backend remoto (S3, Terraform Cloud, etc.) com state **criptografado em repouso e acesso restrito**, já que o state contém a connection string do banco e o `JWT_SECRET` em texto plano
- **Banco com rede restrita**: `block_public_connections` e `block_vpc_connections` do Neon podem ser habilitados depois que a aplicação estiver estável, restringindo o acesso ao banco à rede do próprio provedor

## Saídas

- `backend_url` — URL pública do backend
- `frontend_url` — URL pública do frontend
- `database_connection_uri` — connection string do Postgres (sensível, só aparece com `terraform output -raw database_connection_uri`)
