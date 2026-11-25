# Uptime Monitor — Infra (Terraform)

Provisiona a maior parte da infraestrutura do projeto sem clique manual:

- **[Neon](https://neon.tech)** — Postgres serverless (plano gratuito) — **gerenciado pelo Terraform**
- **[Vercel](https://vercel.com)** — hospeda o frontend Next.js — **gerenciado pelo Terraform**
- **[Render](https://render.com)** — hospeda o backend NestJS a partir do `Dockerfile` do repositório — **criado manualmente** (ver nota abaixo)

## Por que o backend não é 100% Terraform

O provider comunitário `render-oss/render` sempre tenta ler as configurações de log-stream customizado (`log_stream_override`) ao criar um `render_web_service`. No plano gratuito do Render, esse endpoint retorna 403 independente das permissões da API key — é uma limitação do provider, não um erro de configuração. A solução foi criar o serviço manualmente pelo dashboard do Render, usando os valores gerados pelo Terraform (`jwt_secret`, `database_connection_uri`) como variáveis de ambiente.

## Pré-requisitos

- Terraform >= 1.9
- Conta + API token na Vercel e na Neon
- Conta no Render (sem necessidade de API key)
- Os repositórios `uptime-monitor-backend` e `uptime-monitor-frontend` já no GitHub

## Uso

**Nunca** coloque segredos em `terraform.tfvars` versionado. Prefira variáveis de ambiente `TF_VAR_*`, que não tocam o disco fora do state do Terraform:

```bash
export TF_VAR_vercel_api_token="..."
export TF_VAR_neon_api_key="..."
export TF_VAR_neon_org_id="..."   # GET /users/me/organizations na API da Neon

terraform init
terraform apply -var="github_repo_frontend=seu-usuario/uptime-monitor-frontend"
```

Se preferir um arquivo (mais prático pra iterar), copie `terraform.tfvars.example` para `terraform.tfvars` — ele já está no `.gitignore`.

### Passos manuais após o apply

1. **Vercel**: o subdomínio `<project_name>-frontend.vercel.app` é um namespace global e pode já estar em uso por outra pessoa — confira no dashboard da Vercel qual domínio foi atribuído de verdade ao projeto.
2. **Render**: crie o web service manualmente (New → Web Service → conecte o repo do backend → Runtime: Docker). Nas variáveis de ambiente, use:
   - `DATABASE_URL` = `terraform output -raw database_connection_uri`
   - `JWT_SECRET` = `terraform output -raw jwt_secret`
   - `JWT_EXPIRES_IN` = `15m`
   - `NODE_ENV` = `production`
   - `CORS_ORIGIN` = URL real do frontend (passo 1)
3. Depois que o Render atribuir a URL do backend, volte na Vercel e configure `NEXT_PUBLIC_API_URL` apontando pra ela.

## Segurança

- **Nenhum segredo hardcoded**: todas as credenciais (`vercel_api_token`, `neon_api_key`, etc.) são `variable` marcadas `sensitive = true`, sem valores padrão — o Terraform recusa aplicar sem que sejam fornecidas explicitamente
- **`JWT_SECRET` gerado em tempo de apply** via `random_password` (64 caracteres), nunca escrito manualmente em lugar nenhum
- **`.gitignore` cobre**: `*.tfstate` (contém segredos em texto plano), `.terraform/` (binários de provider), `*.tfvars` (exceto o `.example`) — apenas `.terraform.lock.hcl` é versionado, como é prática padrão (pinagem de versão de provider, análogo a um lockfile de npm)
- **State remoto recomendado**: o `terraform { backend }` em `versions.tf` vem comentado como exemplo — para uso além de solo/local, configure um backend remoto (S3, Terraform Cloud, etc.) com state **criptografado em repouso e acesso restrito**, já que o state contém a connection string do banco e o `JWT_SECRET` em texto plano
- **Banco com rede restrita**: `block_public_connections` e `block_vpc_connections` do Neon podem ser habilitados depois que a aplicação estiver estável, restringindo o acesso ao banco à rede do próprio provedor

## Saídas

- `database_connection_uri` — connection string do Postgres (sensível, só aparece com `terraform output -raw database_connection_uri`)
- `jwt_secret` — segredo gerado pro backend (sensível, `terraform output -raw jwt_secret`)
- `note` — lembrete dos passos manuais restantes
