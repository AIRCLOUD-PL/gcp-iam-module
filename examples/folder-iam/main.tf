terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }
}

provider "google" {
  project = "example-project"
}

# Folder-scope IAM bindings, including one IAM Condition that limits a
# break-glass role to a time-bound window.
module "folder_iam" {
  source = "../.."

  scope_type = "folder"
  scope_id   = "123456789012" # numeric folder ID, no "folders/" prefix

  bindings = {
    folder_viewers = {
      role = "roles/viewer"
      members = [
        "group:folder-viewers@example.com",
      ]
    }

    break_glass_admin = {
      role = "roles/owner"
      members = [
        "user:oncall@example.com",
      ]
      condition = {
        title       = "temporary-break-glass-access"
        description = "Break-glass access expires end of 2026."
        expression  = "request.time < timestamp(\"2026-12-31T23:59:59Z\")"
      }
    }
  }
}

output "binding_count" {
  value = module.folder_iam.binding_count
}
