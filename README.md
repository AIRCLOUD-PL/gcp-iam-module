<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# gcp-iam-module

**GCP IAM role-binding Terraform module — parameterised, google 8.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/gcp-iam-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/gcp-iam-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/gcp-iam-module?sort=semver)](https://github.com/AIRCLOUD-PL/gcp-iam-module/releases)

This Terraform module manages GCP IAM role bindings at project, folder, or organization scope, driven by a single map of role -> members.

## Features

- **Any scope**: targets a project, a folder, or an organization through `scope_type` + `scope_id`, without changing which resources get declared (see "Design notes" below).
- **Multiple role bindings at once**: a `bindings` map manages any number of role/member pairs in one module call.
- **Additive, composable bindings**: uses `google_*_iam_member`, never `google_*_iam_binding` — see "Design notes".
- **IAM Conditions**: every binding can carry an optional `condition` (title, description, CEL expression) for time-bound or attribute-bound access.
- **Debuggable by default**: `applied_bindings` and `binding_count` outputs show exactly what was flattened and sent to GCP.

## Usage

Pin the module to a release tag:

```hcl
module "iam" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-iam-module.git?ref=v1.0.0"

  # required inputs
  scope_type = "project"
  scope_id   = "..."
  bindings   = {}
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

```hcl
module "iam" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-iam-module.git?ref=v1.0.0"

  scope_type = "project"
  scope_id   = "my-project-123"

  bindings = {
    viewers = {
      role    = "roles/viewer"
      members = ["group:viewers@example.com"]
    }

    deployer = {
      role    = "roles/storage.objectAdmin"
      members = ["serviceAccount:ci-deployer@my-project-123.iam.gserviceaccount.com"]
      condition = {
        title      = "business-hours-only"
        expression = "request.time.getHours(\"Europe/Warsaw\") >= 7 && request.time.getHours(\"Europe/Warsaw\") < 19"
      }
    }
  }
}
```

## Design notes

### `_member` (additive), not `_binding` (authoritative)

This module grants roles with `google_project_iam_member` / `google_folder_iam_member` / `google_organization_iam_member`, never with their `google_*_iam_binding` counterparts. The difference matters a lot in a reusable module:

- **`google_*_iam_binding` is authoritative**: it owns the *entire* member list for a role at a scope. On every apply, it sets that role's members to exactly what Terraform has — anything added by another Terraform root, another instance of this module, the GCP console, or a `gcloud` command gets silently removed on the next apply. Two independent callers managing the same role at the same scope will fight each other and lose each other's members.
- **`google_*_iam_member` is additive**: each resource instance owns a single `(role, member)` pair. It adds that pair if missing and removes only that pair if the resource is destroyed, leaving every other binding on that role — set by this module or anyone else — untouched.

Because a *module* can't control what else manages IAM at the same scope, `_binding` is only safe when the module (or its caller) is the sole, exclusive owner of every role it touches — an assumption this module deliberately does not make. `_member` gives up a small amount of convenience (Terraform can't natively express "this role must have exactly these members, no more, no less" with an additive resource) in exchange for safe composability, which is the right trade-off for a general-purpose module distributed across many callers and environments.

### Flattening `bindings` into one resource instance per (role, member)

`_member` resources manage a single principal at a time, but the module's public interface (`bindings`) is a map of `role -> members` for ergonomics. `main.tf` flattens that map in `locals.flattened_bindings` into one entry per `(role, member)` pair, keyed as `"<binding_key>:<member>"`, and `for_each`s over the flattened map.

### Picking the resource type at the right scope

Terraform cannot select a resource *type* dynamically from a variable — only resource *instances* can be made conditional via `for_each`/`count`. So all three scope-specific resources (`google_project_iam_member`, `google_folder_iam_member`, `google_organization_iam_member`) are declared in `main.tf`, each gated with:

```hcl
for_each = var.scope_type == "project" ? local.flattened_bindings : {}
```

(and the analogous condition for `"folder"` and `"organization"`). Only the resource matching the caller's `scope_type` ever creates anything; the other two always evaluate to an empty `for_each` and are no-ops.

## Security Features

- **No standing access beyond what's declared**: the module grants exactly the role/member pairs listed in `bindings`, nothing implicit.
- **Safe to compose**: the additive `_member` resources (see "Design notes") mean this module never clobbers IAM bindings managed elsewhere at the same scope.
- **Explicit scope, no fallback**: `scope_type` is validated to one of `"project"` / `"folder"` / `"organization"`; there is no implicit "current project" default that could misapply a binding.
- **IAM Conditions for time/attribute-bound access**: `condition` on any binding lets access expire or apply only to matching resources, instead of defaulting to standing access.

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic Project IAM](./examples/basic-project-iam/) — project scope, two to three role bindings, no conditions.
- [Folder IAM](./examples/folder-iam/) — folder scope, including a time-bound IAM Condition on a break-glass role.
- [Org IAM](./examples/org-iam/) — organization scope, including an attribute-bound IAM Condition.

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 8.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 8.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_folder_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_member) | resource |
| [google_organization_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_project_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bindings"></a> [bindings](#input\_bindings) | Map of IAM role bindings to apply at the given scope, keyed by a logical name of your<br/>choosing (used only to make the map stable and readable; it is not sent to GCP).<br/><br/>Each entry supports:<br/>  - role: the IAM role to grant, e.g. "roles/viewer", "roles/storage.objectAdmin".<br/>  - members: list of principals to grant the role to, each in GCP's<br/>    "type:identifier" form, e.g. "user:alice@example.com",<br/>    "group:team@example.com", "serviceAccount:sa@project.iam.gserviceaccount.com".<br/>  - condition: optional IAM Condition restricting when the binding is active.<br/>    When set, title and expression are required; description is optional. | <pre>map(object({<br/>    role    = string<br/>    members = list(string)<br/>    condition = optional(object({<br/>      title       = string<br/>      description = optional(string)<br/>      expression  = string<br/>    }), null)<br/>  }))</pre> | n/a | yes |
| <a name="input_scope_id"></a> [scope\_id](#input\_scope\_id) | Identifier of the resource the bindings apply to. The expected format depends on scope\_type:<br/>  - "project": the project ID (e.g. "my-project-123").<br/>  - "folder": the numeric folder ID (e.g. "123456789012"), without the "folders/" prefix.<br/>  - "organization": the numeric organization ID (e.g. "123456789012"), without the "organizations/" prefix. | `string` | n/a | yes |
| <a name="input_scope_type"></a> [scope\_type](#input\_scope\_type) | Resource hierarchy level the bindings apply to: "project", "folder", or "organization". | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_applied_bindings"></a> [applied\_bindings](#output\_applied\_bindings) | The flattened map of (role, member) pairs this module applied, keyed as "<binding\_key>:<member>". Useful for debugging what was actually sent to GCP. |
| <a name="output_binding_count"></a> [binding\_count](#output\_binding\_count) | Number of individual (role, member) IAM bindings actually created at the configured scope. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with GCP landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
