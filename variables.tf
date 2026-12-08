# GCP IAM Module Variables

variable "scope_type" {
  description = "Resource hierarchy level the bindings apply to: \"project\", \"folder\", or \"organization\"."
  type        = string

  validation {
    condition     = contains(["project", "folder", "organization"], var.scope_type)
    error_message = "scope_type must be one of: \"project\", \"folder\", \"organization\"."
  }
}

variable "scope_id" {
  description = <<-EOT
    Identifier of the resource the bindings apply to. The expected format depends on scope_type:
      - "project": the project ID (e.g. "my-project-123").
      - "folder": the numeric folder ID (e.g. "123456789012"), without the "folders/" prefix.
      - "organization": the numeric organization ID (e.g. "123456789012"), without the "organizations/" prefix.
  EOT
  type        = string
}

variable "bindings" {
  description = <<-EOT
    Map of IAM role bindings to apply at the given scope, keyed by a logical name of your
    choosing (used only to make the map stable and readable; it is not sent to GCP).

    Each entry supports:
      - role: the IAM role to grant, e.g. "roles/viewer", "roles/storage.objectAdmin".
      - members: list of principals to grant the role to, each in GCP's
        "type:identifier" form, e.g. "user:alice@example.com",
        "group:team@example.com", "serviceAccount:sa@project.iam.gserviceaccount.com".
      - condition: optional IAM Condition restricting when the binding is active.
        When set, title and expression are required; description is optional.
  EOT
  type = map(object({
    role    = string
    members = list(string)
    condition = optional(object({
      title       = string
      description = optional(string)
      expression  = string
    }), null)
  }))

  validation {
    condition     = alltrue([for b in var.bindings : length(b.members) > 0])
    error_message = "Every binding must list at least one member."
  }
}
