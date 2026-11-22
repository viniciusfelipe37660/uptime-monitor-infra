output "backend_url" {
  description = "Public URL of the deployed backend"
  value       = "https://${render_web_service.backend.url}"
}

output "frontend_url" {
  description = "Public URL of the deployed frontend"
  value       = "https://${local.frontend_domain}"
}

output "database_connection_uri" {
  description = "Neon Postgres connection string (sensitive)"
  value       = neon_project.db.connection_uri
  sensitive   = true
}
