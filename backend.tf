# ========================================
# GitLab Managed Terraform State Backend
# ========================================
# Remote state storage using GitLab's HTTP backend
#
# GitLab provides built-in Terraform state management via HTTP API.
# State is encrypted, versioned, and locked automatically.
#
# Configuration is done via environment variables in GitLab CI/CD:
# - TF_ADDRESS, TF_USERNAME, TF_PASSWORD set automatically
# - No manual backend configuration needed in CI/CD
#
# For local development, pass backend config:
# terraform init \
#   -backend-config="address=https://gitlab.com/api/v4/projects/PROJECT_ID/terraform/state/STATE_NAME" \
#   -backend-config="lock_address=https://gitlab.com/api/v4/projects/PROJECT_ID/terraform/state/STATE_NAME/lock" \
#   -backend-config="unlock_address=https://gitlab.com/api/v4/projects/PROJECT_ID/terraform/state/STATE_NAME/lock" \
#   -backend-config="username=YOUR_GITLAB_USERNAME" \
#   -backend-config="password=YOUR_GITLAB_ACCESS_TOKEN" \
#   -backend-config="lock_method=POST" \
#   -backend-config="unlock_method=DELETE" \
#   -backend-config="retry_wait_min=5"

terraform {
  required_version = ">= 1.0"

  backend "http" {
    # Backend configuration provided via:
    # - GitLab CI/CD: Automatic via environment variables
    # - Local development: terraform init -backend-config flags
  }
}
