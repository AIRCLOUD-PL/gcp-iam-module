# Contributing to gcp-iam-module

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade GCP Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **Go**: >= 1.22
- **gcloud CLI**: Latest version
- **Git**: Latest version
- **Valid GCP project/folder/organization** with appropriate IAM Admin permissions at the scope you are testing against

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/gcp-iam-module.git
cd gcp-iam-module
```

### 2. Set Up GCP Credentials
```bash
# Method 1: gcloud CLI
gcloud auth login
gcloud auth application-default login
gcloud config set project "your-project-id"

# Method 2: Service Account Key (CI / automation)
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export GOOGLE_PROJECT="your-project-id"
```

### 3. Test Environment
```bash
# Validate the module
terraform init -backend=false
terraform validate

# Validate an example
cd examples/basic-project-iam
terraform init -backend=false
terraform validate
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Add tests for new functionality
- Update documentation

### 3. Run Tests Locally
```bash
# Validate Terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve test reliability

### ✨ New Features
- Add new binding shapes or scope coverage
- Enhance existing module inputs/outputs
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

### 🧪 Testing
- Add test coverage
- Improve test reliability
- Add security tests

## 📐 Coding Standards

### Terraform Code
```hcl
# Use additive *_member resources, never the authoritative *_binding
# resources, so this module composes safely with bindings set elsewhere
resource "google_project_iam_member" "this" {
  for_each = var.scope_type == "project" ? local.flattened_bindings : {}

  project = var.scope_id
  role    = each.value.role
  member  = each.value.member
}
```

### Go Test Code
```go
func TestGcpIamModule(t *testing.T) {
    t.Parallel()

    // Setup test configuration
    config := TestConfig{
        ScopeID: os.Getenv("TEST_GCP_IAM_PROJECT_ID"),
        // ... other config
    }

    // Skip if credentials not available
    if config.ScopeID == "" {
        t.Skip("Skipping test - GCP credentials not configured")
    }

    // Test implementation
    // ...
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ Use `google_*_iam_member` (additive) resources only — never `google_*_iam_binding` (authoritative) resources, which clobber bindings set outside this module
- ✅ Keep `scope_type`/`scope_id` validation strict so bindings cannot land at the wrong resource hierarchy level by accident
- ✅ Support IAM Conditions (`condition`) for any binding that should be time-bound or attribute-bound rather than standing access
- ✅ Follow Google Cloud's IAM best practices

### Security Testing
- All modules must pass security compliance tests
- Regular vulnerability scanning required
- Security audit before major releases

## 📊 Module Structure

This module follows this structure:
```
gcp-iam-module/
├── main.tf              # Main resources
├── variables.tf         # Input variables
├── outputs.tf          # Output values
├── versions.tf         # Provider versions
├── README.md           # Module documentation
├── SECURITY.md         # Security considerations
├── examples/
│   ├── basic-project-iam/  # Project scope, no conditions
│   ├── folder-iam/         # Folder scope, with a condition
│   └── org-iam/            # Organization scope, with a condition
├── test/
│   ├── go.mod         # Go module definition
│   └── *_test.go      # Terratest files
└── .github/workflows/ # CI/CD pipeline
```

## 🧪 Testing Requirements

### Unit Tests
- Test all module functionality
- Validate security configurations
- Check compliance requirements

### Integration Tests
- Multi-environment testing
- Cross-module compatibility
- End-to-end scenarios

### Security Tests
- Scope validation (project/folder/organization)
- Additive-binding behaviour verification (no clobbering of externally-managed bindings)
- IAM Condition enforcement checks

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully
  - [ ] Go code builds without errors
  - [ ] All tests pass locally
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided
  - [ ] CHANGELOG updated

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code
  - [ ] Compliance requirements met
  - [ ] Security tests added

- [ ] **Testing**
  - [ ] New tests for new functionality
  - [ ] Existing tests still pass
  - [ ] Test coverage maintained
  - [ ] Integration tests updated

## 🎖️ Recognition

Contributors will be recognized in:
- Release notes
- Repository contributors section
- Annual contributor appreciation
- Technical blog posts (with permission)

## 📞 Getting Help

### Communication Channels
- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and ideas
- **Slack**: `#gcp-modules` channel (internal)
- **Email**: gcp-modules@aircloud.pl

### Code Review Process
1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Peer Review**: At least 2 approvals required
3. **Security Review**: Security team review for sensitive changes
4. **Maintainer Approval**: Final approval from module maintainers

## 🏆 Contributor Levels

### 🌟 Contributor
- Submit PRs and issues
- Participate in discussions
- Help with documentation

### 🚀 Regular Contributor
- Consistent contributions
- Help review other PRs
- Mentor new contributors

### 👑 Maintainer
- Module ownership
- Release management
- Strategic planning

## 📜 Code of Conduct

We follow the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Please read and follow these guidelines to ensure a welcoming environment for all contributors.

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project.

---

**Happy Contributing!** 🎉

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
