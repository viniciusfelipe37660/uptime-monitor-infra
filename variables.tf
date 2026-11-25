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

variable "neon_api_key" {
  description = "Neon API key (create at console.neon.tech/app/settings/api-keys)"
  type        = string
  sensitive   = true
}

variable "neon_org_id" {
  description = "Neon organization ID (find via GET /users/me/organizations, or in the console URL)"
  type        = string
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
