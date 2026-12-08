# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **Additive, not authoritative, by design**: the module grants IAM roles with `google_*_iam_member` resources, which only ever add or remove the single (role, member) pair they manage. It never uses the authoritative `google_*_iam_binding` resources, which would silently remove bindings set elsewhere at the same scope on every apply. This makes the module safe to compose with other Terraform roots, other instances of this module, and manual `gcloud`/console changes at the same scope.
- **Least privilege by composition**: the module grants exactly the (role, member) pairs listed in `bindings` — nothing implicit, no wildcard roles, no default-allow.
- **Explicit scope**: `scope_type` and `scope_id` make it unambiguous whether a binding lands on a project, a folder, or an organization; there is no implicit "current project" fallback.
- **IAM Conditions supported**: every binding can carry a `condition` (title, optional description, CEL `expression`), so time-bound or attribute-bound access can be expressed instead of standing access.

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
