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

# Organization-scope IAM bindings, including an IAM Condition that scopes a
# security-reviewer role to resources tagged as non-production.
module "org_iam" {
  source = "../.."

  scope_type = "organization"
  scope_id   = "123456789012" # numeric organization ID, no "organizations/" prefix

  bindings = {
    org_security_reviewers = {
      role = "roles/iam.securityReviewer"
      members = [
        "group:security-team@example.com",
      ]
    }

    nonprod_debuggers = {
      role = "roles/cloudtrace.user"
      members = [
        "group:sre-team@example.com",
      ]
      condition = {
        title      = "nonprod-only"
        expression = "resource.matchTag(\"environment\", \"nonprod\")"
      }
    }
  }
}

output "binding_count" {
  value = module.org_iam.binding_count
}
