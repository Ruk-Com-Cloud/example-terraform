provider "openstack" {
  auth_url    = var.auth_url
  user_name   = var.user_name
  password    = var.password
  domain_name = var.domain_name
  tenant_name = var.tenant_name
  region      = var.region
}

# ========================================
# Kubernetes Provider
# ========================================
# Configured to use kubeconfig generated after cluster creation
# The kubeconfig file will be created by a null_resource provisioner
# Note: This will fail until kubeconfig file is generated. Use `-target` for initial deployment.

provider "kubernetes" {
  config_path = "./kubeconfig"
}

# ========================================
# Helm Provider
# ========================================
# Configured to use the same kubeconfig as Kubernetes provider
# Note: This will fail until kubeconfig file is generated. Use `-target` for initial deployment.

provider "helm" {
  kubernetes {
    config_path = "./kubeconfig"
  }
}