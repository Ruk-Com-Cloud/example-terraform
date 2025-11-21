# ========================================
# Network Module
# ========================================

module "network" {
  source = "./modules/network"

  project_name          = var.project_name
  environment           = var.environment
  external_network_name = var.external_network_name
  private_subnet_cidr   = var.private_subnet_cidr
  dns_nameservers       = var.dns_nameservers
  allowed_ssh_cidr      = var.allowed_ssh_cidr
}

# ========================================
# Compute Module
# ========================================

module "compute" {
  source = "./modules/compute"

  project_name                  = var.project_name
  environment                   = var.environment
  public_key_path               = var.public_key_path
  image_name                    = var.image_name
  jumphost_flavor               = var.jumphost_flavor
  postgres_flavor               = var.postgres_flavor
  postgres_count                = var.postgres_count
  private_network_id            = module.network.private_network_id
  jumphost_security_group_name  = module.network.jumphost_security_group_name
  postgres_security_group_name  = module.network.postgres_security_group_name
  floating_ip_pool              = var.external_network_name

  depends_on = [module.network]
}

# ========================================
# Kubernetes Module
# ========================================
# Temporarily disabled - template not found in environment
# To enable: uncomment this block and update k8s_template_name in terraform.tfvars

# module "kubernetes" {
#   source = "./modules/kubernetes"
#
#   project_name   = var.project_name
#   environment    = var.environment
#   cluster_name   = var.k8s_cluster_name
#   template_name  = var.k8s_template_name
#   master_count   = var.k8s_master_count
#   node_count     = var.k8s_node_count
#   master_flavor  = var.k8s_master_flavor
#   worker_flavor  = var.k8s_worker_flavor
#   keypair_name   = var.k8s_keypair_name != "" ? var.k8s_keypair_name : module.compute.keypair_name
#   create_timeout = 60
#
#   depends_on = [module.network]
# }
