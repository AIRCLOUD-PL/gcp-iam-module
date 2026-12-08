package test

import (
	"os"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

// TestConfig represents the test configuration for the IAM module
type TestConfig struct {
	ProjectID string
}

// TestGcpIamModule exercises the basic-project-iam example end to end.
// It requires a real GCP project with IAM Admin permissions, so it is
// skipped unless TEST_GCP_IAM_PROJECT_ID is set.
func TestGcpIamModule(t *testing.T) {
	t.Parallel()

	config := TestConfig{
		ProjectID: os.Getenv("TEST_GCP_IAM_PROJECT_ID"),
	}

	if config.ProjectID == "" {
		t.Skip("Skipping test - TEST_GCP_IAM_PROJECT_ID not configured")
	}

	terraformDir := "../examples/basic-project-iam"

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: terraformDir,
		Vars: map[string]interface{}{
			"scope_id": config.ProjectID,
		},
	})

	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	bindingCount := terraform.Output(t, terraformOptions, "binding_count")
	assert.NotEmpty(t, bindingCount)
}
