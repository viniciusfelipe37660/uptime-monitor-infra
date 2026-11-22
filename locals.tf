locals {
  # Predictable .vercel.app subdomain, so the backend's CORS_ORIGIN can be
  # set without creating a circular dependency between the two resources.
  frontend_domain = "${var.project_name}-frontend.vercel.app"
}
