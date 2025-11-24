# GitLab CI/CD and State Management Setup Guide

Complete guide for setting up GitLab CI/CD with GitLab-managed Terraform state for this project.

## Overview

This setup uses:

- **GitLab CI/CD**: Automated pipeline for Terraform operations
- **GitLab Managed State**: HTTP-based backend for state storage
- **No external dependencies**: Everything managed within GitLab

## Prerequisites

- GitLab account (free tier is sufficient)
- Git installed locally
- Terraform >= 1.0 installed locally
- OpenStack credentials for Virtuozzo

## Step 1: Create GitLab Project

### Option A: New Project

1. Go to [gitlab.com](https://gitlab.com)
2. Click **New project** > **Create blank project**
3. Enter project details:
   - **Project name**: `example-terraform`
   - **Visibility**: Private (recommended)
4. Click **Create project**

### Option B: Import from GitHub

1. Go to [gitlab.com](https://gitlab.com)
2. Click **New project** > **Import project** > **GitHub**
3. Authenticate with GitHub
4. Select repository to import
5. Click **Import**

## Step 2: Push Code to GitLab

If creating new project:

```bash
# Add GitLab as remote
git remote add gitlab <your-gitlab-project-url>

# Push code
git push -u gitlab main
```

If imported from GitHub, code is already there.

## Step 3: Get Project ID

1. In GitLab, go to your project
2. Project ID is visible on the project overview page (below project name)
3. Example: `12345678`
4. **Save this ID** - you'll need it for local development

## Step 4: Configure CI/CD Variables

1. In GitLab project, go to **Settings** > **CI/CD**
2. Expand **Variables** section
3. Add the following variables:

### Required OpenStack Variables

| Key | Value | Type | Protected | Masked |
|-----|-------|------|-----------|--------|
| `TF_VAR_auth_url` | `https://your-endpoint:5000/v3` | Variable | ✓ | ✗ |
| `TF_VAR_user_name` | Your OpenStack username | Variable | ✓ | ✓ |
| `TF_VAR_password` | Your OpenStack password | Variable | ✓ | ✓ |
| `TF_VAR_domain_name` | `ruk-com` (or your domain) | Variable | ✓ | ✗ |
| `TF_VAR_tenant_name` | `terraform-demo` (or your tenant) | Variable | ✓ | ✗ |
| `TF_VAR_region` | `RegionOne` (or your region) | Variable | ✓ | ✗ |

### Required SSH Key Variable

| Key | Value | Type | Protected | Masked |
|-----|-------|------|-----------|--------|
| `TF_VAR_public_key` | Your SSH public key content | Variable | ✓ | ✗ |

**To get your SSH public key:**

```bash
cat ~/.ssh/id_rsa.pub
```

Copy the entire output and paste as the variable value.

### Required GitLab Token Variable

| Key | Value | Type | Protected | Masked |
|-----|-------|------|-----------|--------|
| `GITLAB_ACCESS_TOKEN` | Your GitLab Personal Access Token | Variable | ✓ | ✓ |

**To create a Personal Access Token:**

1. Click your avatar > **Edit profile**
2. Go to **Access Tokens** in left menu
3. Click **Add new token**
4. Name: `terraform-ci`
5. Scopes: Check `api` and `read_api`
6. Click **Create personal access token**
7. Copy the token and add as variable

### Optional Project Variables

Add other variables from your `terraform.tfvars`:

| Key | Example Value | Protected | Masked |
|-----|---------------|-----------|--------|
| `TF_VAR_project_name` | `demo` | ✓ | ✗ |
| `TF_VAR_environment` | `dev` | ✓ | ✗ |
| `TF_VAR_image_name` | `Ubuntu 24.04` | ✓ | ✗ |
| `TF_VAR_jumphost_flavor` | `small` | ✓ | ✗ |
| `TF_VAR_postgres_flavor` | `medium` | ✓ | ✗ |
| `TF_VAR_postgres_count` | `3` | ✓ | ✗ |

**Notes:**

- **Protected**: Only available on protected branches (main)
- **Masked**: Hidden in job logs
- Mark sensitive values (passwords, tokens) as **Masked**

## Step 5: Verify Pipeline Configuration

1. Check that `.gitlab-ci.yml` exists in repository root
2. Review pipeline stages:
   - **validate**: Format check and validation
   - **plan**: Generate execution plan
   - **apply**: Apply changes (manual approval)

## Step 6: Test Pipeline

### Trigger First Pipeline

1. Make a small change or push `.gitlab-ci.yml`
2. Push to main branch:

   ```bash
   git push gitlab main
   ```

3. Go to **CI/CD** > **Pipelines** in GitLab
4. Watch pipeline execute

### Expected Pipeline Flow

1. **validate stage** runs:
   - `fmt`: Check formatting (may fail if code not formatted)
   - `validate`: Validate configuration

2. **plan stage** runs:
   - Generates terraform plan
   - Saves plan artifact

3. **apply stage** appears:
   - Shows as **blocked** (requires manual approval)
   - Don't run yet on first setup

## Step 7: Setup Local Development

### Create Personal Access Token

1. In GitLab, click your avatar > **Edit profile**
2. Go to **Access Tokens** in left menu
3. Click **Add new token**
4. Configure token:
   - **Token name**: `terraform-local`
   - **Scopes**: Check `api` and `read_api`
   - **Expiration**: Set expiration date or no expiration
5. Click **Create personal access token**
6. **Copy token** (won't be shown again!)

### Configure Local Environment

Create a script to initialize Terraform locally:

**File: `terraform-init-local.sh`**

```bash
#!/bin/bash

# GitLab configuration
export GITLAB_PROJECT_ID="12345678"  # Replace with your project ID
export GITLAB_USERNAME="your-username"  # Replace with your GitLab username
export GITLAB_TOKEN="your-token"  # Replace with your access token

# Initialize Terraform with GitLab backend
terraform init \
  -backend-config="address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default" \
  -backend-config="lock_address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default/lock" \
  -backend-config="unlock_address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default/lock" \
  -backend-config="username=${GITLAB_USERNAME}" \
  -backend-config="password=${GITLAB_TOKEN}" \
  -backend-config="lock_method=POST" \
  -backend-config="unlock_method=DELETE" \
  -backend-config="retry_wait_min=5"
```

Make executable and run:

```bash
chmod +x terraform-init-local.sh
./terraform-init-local.sh
```

**Important**: Add to `.gitignore`:

```
terraform-init-local.sh
```

### Alternative: Environment Variables

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
export GITLAB_PROJECT_ID="12345678"
export GITLAB_USERNAME="your-username"
export GITLAB_TOKEN="your-token"
```

Then initialize:

```bash
terraform init \
  -backend-config="address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default" \
  -backend-config="lock_address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default/lock" \
  -backend-config="unlock_address=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/terraform/state/default/lock" \
  -backend-config="username=${GITLAB_USERNAME}" \
  -backend-config="password=${GITLAB_TOKEN}" \
  -backend-config="lock_method=POST" \
  -backend-config="unlock_method=DELETE" \
  -backend-config="retry_wait_min=5"
```

## Step 8: Migrate Existing State (If Applicable)

If you have existing local state:

```bash
# Backup current state
cp terraform.tfstate terraform.tfstate.backup

# Initialize with GitLab backend
./terraform-init-local.sh

# Terraform will ask to migrate state
# Type: yes
```

Verify in GitLab:

1. Go to **Infrastructure** > **Terraform states**
2. Check that state was uploaded

## Step 9: View and Manage State

### View State in GitLab UI

1. Go to **Infrastructure** > **Terraform states**
2. Select state name (default: `default`)
3. View:
   - State versions
   - Lock status
   - State JSON (click **Download**)

### View State Locally

```bash
# List resources
terraform state list

# Show specific resource
terraform state show <resource-address>

# View entire state
terraform show
```

## Step 10: Run Your First Deployment

### Via GitLab CI/CD (Recommended)

1. Ensure pipeline has run successfully (green checkmark)
2. Go to **CI/CD** > **Pipelines**
3. Click on latest pipeline
4. In **apply** stage, click play button (▶)
5. Confirm you want to run manual job
6. Watch logs for terraform apply output
7. Verify deployment in Virtuozzo

### Via Local Development

```bash
# Ensure backend is initialized
./terraform-init-local.sh

# Plan changes
terraform plan

# Apply changes
terraform apply
```

## Workflow Overview

### For Merge Requests

1. Create feature branch:

   ```bash
   git checkout -b feature/my-change
   ```

2. Make changes to `.tf` files

3. Commit and push:

   ```bash
   git add .
   git commit -m "Add jumphost configuration"
   git push gitlab feature/my-change
   ```

4. Create Merge Request in GitLab

5. Pipeline automatically runs:
   - Validates configuration
   - Generates plan
   - Shows plan in pipeline logs

6. Review plan output

7. Merge if plan looks good

### For Main Branch

1. After merge to main, pipeline runs automatically

2. **apply** job waits for manual approval

3. Click play button to apply changes

4. Monitor apply logs

5. Verify infrastructure changes

## State Locking

GitLab automatically handles state locking:

- **Lock acquired**: When terraform plan/apply runs
- **Lock released**: When operation completes
- **Lock info**: Visible in GitLab UI under Terraform states

If state is stuck locked:

1. Go to **Infrastructure** > **Terraform states**
2. Click **Remove lock** button
3. Or use CLI:

   ```bash
   terraform force-unlock <lock-id>
   ```

## Troubleshooting

### Issue: "Error loading state: HTTP remote state endpoint requires auth"

**Solution**: Ensure backend configuration includes username and password.

```bash
# Verify environment variables are set
echo $GITLAB_PROJECT_ID
echo $GITLAB_USERNAME
echo $GITLAB_TOKEN

# Re-run init
./terraform-init-local.sh
```

### Issue: "403 Forbidden" when accessing state

**Solution**: Check Personal Access Token has correct scopes (`api`, `read_api`).

### Issue: Pipeline fails with "No such project"

**Solution**: Verify:

- `CI_PROJECT_ID` is correct
- Project visibility allows CI/CD access
- GitLab CI/CD is enabled (Settings > General > Visibility)

### Issue: "Permission denied" in pipeline

**Solution**: Check CI/CD variables are marked as **Protected** and pipeline runs on protected branch (main).

### Issue: State locked and can't release

**Solution**:

1. Check who holds lock in GitLab UI
2. Wait for operation to complete
3. Force unlock if necessary (GitLab UI or `terraform force-unlock`)

### Issue: Variables not found in pipeline

**Solution**:

- Verify all `TF_VAR_*` variables are set in GitLab CI/CD settings
- Check variable names match exactly (case-sensitive)
- Ensure variables are marked as **Protected** for protected branches

## Security Best Practices

1. ✅ **Mark sensitive variables as Masked** in GitLab
2. ✅ **Use Protected variables** for production
3. ✅ **Enable branch protection** for main branch
4. ✅ **Require approvals** for merges to main
5. ✅ **Rotate access tokens** periodically
6. ✅ **Use minimal token scopes** needed
7. ✅ **Review pipeline logs** for sensitive data leaks
8. ✅ **Add terraform-init-local.sh to .gitignore**

## Advanced Configuration

### Multiple State Names

Use different state names for different environments:

```yaml
# In .gitlab-ci.yml
variables:
  TF_STATE_NAME: "production"  # or "staging", "dev"
```

### Custom Terraform Version

```yaml
# In .gitlab-ci.yml
image:
  name: hashicorp/terraform:1.5.0  # Specify version
```

### Auto-apply Without Manual Approval

Remove `when: manual` from apply job in `.gitlab-ci.yml`:

```yaml
apply:
  stage: apply
  script:
    - terraform apply -auto-approve plan.tfplan
  # Remove 'when: manual' line
```

**Warning**: Not recommended for production!

## Monitoring and Notifications

### Pipeline Notifications

Configure in **Settings** > **Integrations**:

- Slack notifications
- Email notifications
- Microsoft Teams
- Webhook notifications

### Audit Logs

View in **Security & Compliance** > **Audit Events**:

- Who ran pipelines
- State changes
- Variable modifications

## Cost Monitoring

**GitLab Free Tier:**

- 400 CI/CD minutes per month
- Unlimited state storage
- Unlimited state versions

**CI/CD Minutes Usage:**

- Each pipeline consumes ~2-5 minutes
- Check usage: **Settings** > **Usage Quotas**

## Next Steps

- [ ] Test full workflow with test branch
- [ ] Document process for team
- [ ] Set up protected branches
- [ ] Configure merge request approvals
- [ ] Set up pipeline notifications
- [ ] Review and adjust CI/CD pipeline as needed
- [ ] Train team on GitLab workflow

## Resources

- [GitLab Managed Terraform State Documentation](https://docs.gitlab.com/ee/user/infrastructure/iac/terraform_state.html)
- [GitLab CI/CD Documentation](https://docs.gitlab.com/ee/ci/)
- [Terraform HTTP Backend](https://developer.hashicorp.com/terraform/language/settings/backends/http)
- [GitLab API Documentation](https://docs.gitlab.com/ee/api/)
