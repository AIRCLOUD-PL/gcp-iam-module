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

# Project-scope IAM bindings: a handful of role -> members pairs, no
# conditions. This is the shape most callers reach for first.
module "project_iam" {
  source = "../.."

  scope_type = "project"
  scope_id   = "example-project"

  bindings = {
    viewers = {
      role = "roles/viewer"
      members = [
        "group:viewers@example.com",
        "user:alice@example.com",
      ]
    }

    editors = {
      role = "roles/editor"
      members = [
        "group:platform-team@example.com",
      ]
    }

    storage_admins = {
      role = "roles/storage.objectAdmin"
      members = [
        "serviceAccount:ci-deployer@example-project.iam.gserviceaccount.com",
      ]
    }
  }
}

output "binding_count" {
  value = module.project_iam.binding_count
}

output "applied_bindings" {
  value = module.project_iam.applied_bindings
}
