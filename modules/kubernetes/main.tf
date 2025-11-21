# ========================================
# Data Sources
# ========================================

data "openstack_containerinfra_clustertemplate_v1" "template" {
  name = var.template_name
}

# ========================================
# Kubernetes Cluster
# ========================================

resource "openstack_containerinfra_cluster_v1" "cluster" {
  name                = var.cluster_name
  cluster_template_id = data.openstack_containerinfra_clustertemplate_v1.template.id
  master_count        = var.master_count
  node_count          = var.node_count
  master_flavor       = var.master_flavor
  flavor              = var.worker_flavor
  keypair             = var.keypair_name

  labels = {
    environment = var.environment
    project     = var.project_name
  }

  create_timeout = var.create_timeout
}
