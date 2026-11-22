variable "vercel_api_token" {
  description = "Vercel API token (create at vercel.com/account/tokens)"
  type        = string
  sensitive   = true
}

variable "vercel_team_id" {
  description = "Vercel team ID (leave null to use the token's personal account)"
  type        = string
  default     = null
}

variable "render_api_key" {
  description = "Render API key (create at dashboard.render.com/u/settings#api-keys)"
  type        = string
  sensitive   = true
}

variable "render_owner_id" {
  description = "Render workspace/owner ID"
  type        = string
  sensitive   = true
}

variable "neon_api_key" {
  description = "Neon API key (create at console.neon.tech/app/settings/api-keys)"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Base name used for all provisioned resources"
  type        = string
  default     = "uptime-monitor"
}

variable "github_repo_frontend" {
  description = "owner/repo of the frontend repository, for Vercel's Git integration"
  type        = string
}

variable "github_repo_backend" {
  description = "owner/repo of the backend repository, for Render's Git integration"
  type        = string
}
