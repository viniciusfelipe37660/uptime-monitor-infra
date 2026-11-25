provider "vercel" {
  api_token = var.vercel_api_token
  team      = var.vercel_team_id
}

provider "neon" {
  api_key = var.neon_api_key
}

# --- Database --------------------------------------------------------------

resource "neon_project" "db" {
  name      = var.project_name
  region_id = "aws-us-east-1"
  org_id    = var.neon_org_id

  # Free tier: autoscaling/suspend settings are locked to the plan's
  # defaults (which already scale-to-zero when idle) and can't be changed.
  # History retention is capped at 6h on the free tier (provider default is 24h).
  history_retention_seconds = 21600
}

# --- Secrets generated at apply time, never hardcoded -----------------------

resource "random_password" "jwt_secret" {
  length  = 64
  special = true
}

# --- Backend (Render) --------------------------------------------------------
#
# NOT managed by Terraform. The render-oss/render provider's render_web_service
# resource unconditionally reads back log-stream-override settings after
# creating a service, which 403s on Render's free plan regardless of API key
# scope — a provider limitation, not a config issue. Create the service once
# manually in the Render dashboard (Docker runtime, repo's Dockerfile) using
# the outputs below for its env vars. See README for the full walkthrough.

# --- Frontend (Vercel) -------------------------------------------------------

resource "vercel_project" "frontend" {
  name      = "${var.project_name}-frontend"
  framework = "nextjs"

  git_repository = {
    type = "github"
    repo = var.github_repo_frontend
  }
}

# No vercel_project_domain resource: the natural "<name>.vercel.app" subdomain
# is a global namespace and may already be taken by someone else (it was,
# here). Vercel auto-assigns a production domain on first deploy — check the
# Vercel dashboard for the real URL and use that for Render's CORS_ORIGIN.
