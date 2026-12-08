# GCP IAM Module Outputs

output "binding_count" {
  description = "Number of individual (role, member) IAM bindings actually created at the configured scope."
  value       = length(local.flattened_bindings)
}

output "applied_bindings" {
  description = "The flattened map of (role, member) pairs this module applied, keyed as \"<binding_key>:<member>\". Useful for debugging what was actually sent to GCP."
  value       = local.flattened_bindings
}
