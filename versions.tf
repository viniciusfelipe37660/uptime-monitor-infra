terraform {
  required_version = ">= 1.9.0"

  required_providers {
    vercel = {
      source  = "vercel/vercel"
      version = "~> 2.0"
    }
    render = {
      source  = "render-oss/render"
      version = "~> 1.5"
    }
    neon = {
      source  = "kislerdm/neon"
      version = "~> 0.8"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Remote state — do not use local state for infra with live secrets.
  # Configure a backend before running `terraform init` in a shared/team setup:
  #
  # backend "s3" {
  #   bucket = "your-tfstate-bucket"
  #   key    = "uptime-monitor/terraform.tfstate"
  #   region = "us-east-1"
  # }
}
