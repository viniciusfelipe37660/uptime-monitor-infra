output "database_connection_uri" {
  description = "Neon Postgres connection string — paste into Render's DATABASE_URL"
  value       = neon_project.db.connection_uri
  sensitive   = true
}

output "jwt_secret" {
  description = "Generated JWT secret — paste into Render's JWT_SECRET"
  value       = random_password.jwt_secret.result
  sensitive   = true
}

output "note" {
  description = "Manual steps still required after apply"
  value       = <<-EOT
    1. Check the Vercel dashboard for the frontend's assigned *.vercel.app domain
       (the project name's exact subdomain may be taken by someone else globally).
    2. Create the backend web service manually in the Render dashboard (Docker
       runtime, this repo's Dockerfile) using database_connection_uri and
       jwt_secret above, and CORS_ORIGIN set to the frontend's real domain.
    3. Once the backend has a URL, set NEXT_PUBLIC_API_URL on the Vercel
       project to point to it.
  EOT
}
