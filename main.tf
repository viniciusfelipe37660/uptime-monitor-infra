provider "vercel" {
  api_token = var.vercel_api_token
  team      = var.vercel_team_id
}

provider "render" {
  api_key  = var.render_api_key
  owner_id = var.render_owner_id
}

provider "neon" {
  api_key = var.neon_api_key
}

# --- Database --------------------------------------------------------------

resource "neon_project" "db" {
  name      = var.project_name
  region_id = "aws-us-east-1"

  autoscaling_limit_min_cu = 0.25
  autoscaling_limit_max_cu = 1

  # Reclaims idle compute after 5 min — keeps a side project's bill near zero.
  suspend_timeout_seconds = 300
}

# --- Secrets generated at apply time, never hardcoded -----------------------

resource "random_password" "jwt_secret" {
  length  = 64
  special = true
}

# --- Backend (Render) --------------------------------------------------------

resource "render_web_service" "backend" {
  name   = "${var.project_name}-backend"
  plan   = "starter"
  region = "oregon"

  runtime_source = {
    docker = {
      repo_url        = "https://github.com/${var.github_repo_backend}"
      branch          = "main"
      dockerfile_path = "./Dockerfile"
      context         = "."
    }
  }

  env_vars = {
    NODE_ENV = { value = "production" }
    PORT     = { value = "3000" }

    DATABASE_URL = { value = neon_project.db.connection_uri }

    JWT_SECRET     = { value = random_password.jwt_secret.result }
    JWT_EXPIRES_IN = { value = "15m" }

    CORS_ORIGIN = { value = "https://${local.frontend_domain}" }
  }
}

# --- Frontend (Vercel) -------------------------------------------------------

resource "vercel_project" "frontend" {
  name      = "${var.project_name}-frontend"
  framework = "nextjs"

  git_repository = {
    type = "github"
    repo = var.github_repo_frontend
  }

  environment = [
    {
      key    = "NEXT_PUBLIC_API_URL"
      value  = "https://${render_web_service.backend.url}"
      target = ["production", "preview"]
    }
  ]
}

resource "vercel_project_domain" "frontend_url" {
  project_id = vercel_project.frontend.id
  domain     = local.frontend_domain
}
