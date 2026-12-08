# GCP IAM Role Bindings Module
#
# Applies IAM role bindings at project, folder, or organization scope, driven by a
# map of role -> members (variable "bindings").
#
# Design choice: *_member resources, not *_binding
# ---------------------------------------------------
# This module uses google_project_iam_member / google_folder_iam_member /
# google_organization_iam_member (additive: one principal per role per resource)
# rather than their *_binding counterparts (authoritative: one resource replaces
# the *entire* set of members for a role at that scope on every apply).
#
# A *_binding resource takes exclusive ownership of a role's member list. If any
# other Terraform root module, another instance of this module, the console, or
# an engineer running gcloud also manages that role at the same scope, the next
# apply from whichever side runs last silently drops the other side's members.
# That makes *_binding unsafe to compose: callers of a reusable module have no
# way to guarantee they are the sole owner of a given role at a given scope.
#
# *_member resources only ever add or remove the single member they were created
# for, leaving bindings set elsewhere untouched. That is slightly less convenient
# (Terraform can't natively express "ensure a role has these members exactly" with
# an additive resource), so this module flattens the `bindings` map into one
# (role, member) pair per resource instance to get there safely. See README.md
# "Design notes" for the full rationale.
#
# Picking the resource type: three resource blocks, one active
# ---------------------------------------------------------------
# Terraform cannot select a resource *type* dynamically based on a variable -
# only resource *instances* (via for_each/count) can be conditional. So all three
# scope-specific resources are declared below, each gated by
# `var.scope_type == "<scope>" ? local.flattened_bindings : {}`. Only the resource
# matching the caller's scope_type ever creates anything; the other two always
# evaluate to an empty for_each and create nothing.

locals {
  # Flatten the bindings map (role + list(members)) into one entry per
  # (role, member) pair, since the *_member resources manage a single
  # principal at a time. Keyed by "<binding_key>:<member>" so every entry
  # has a stable, unique for_each key.
  flattened_bindings = merge([
    for binding_key, binding in var.bindings : {
      for member in binding.members : "${binding_key}:${member}" => {
        role      = binding.role
        member    = member
        condition = binding.condition
      }
    }
  ]...)
}

# ---------------------------------------------------------------------------
# Project scope
# ---------------------------------------------------------------------------
resource "google_project_iam_member" "this" {
  for_each = var.scope_type == "project" ? local.flattened_bindings : {}

  project = var.scope_id
  role    = each.value.role
  member  = each.value.member

  dynamic "condition" {
    for_each = each.value.condition != null ? [each.value.condition] : []
    content {
      title       = condition.value.title
      description = condition.value.description
      expression  = condition.value.expression
    }
  }
}

# ---------------------------------------------------------------------------
# Folder scope
# ---------------------------------------------------------------------------
resource "google_folder_iam_member" "this" {
  for_each = var.scope_type == "folder" ? local.flattened_bindings : {}

  folder = var.scope_id
  role   = each.value.role
  member = each.value.member

  dynamic "condition" {
    for_each = each.value.condition != null ? [each.value.condition] : []
    content {
      title       = condition.value.title
      description = condition.value.description
      expression  = condition.value.expression
    }
  }
}

# ---------------------------------------------------------------------------
# Organization scope
# ---------------------------------------------------------------------------
resource "google_organization_iam_member" "this" {
  for_each = var.scope_type == "organization" ? local.flattened_bindings : {}

  org_id = var.scope_id
  role   = each.value.role
  member = each.value.member

  dynamic "condition" {
    for_each = each.value.condition != null ? [each.value.condition] : []
    content {
      title       = condition.value.title
      description = condition.value.description
      expression  = condition.value.expression
    }
  }
}
