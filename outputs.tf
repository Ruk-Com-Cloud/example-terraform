# ========================================
# Network Outputs
# ========================================

output "private_network_id" {
  description = "ID of the private network"
  value       = module.network.private_network_id
}

output "private_subnet_cidr" {
  description = "CIDR block of the private subnet"
  value       = module.network.private_subnet_cidr
}

output "router_id" {
  description = "ID of the router"
  value       = module.network.router_id
}

# ========================================
# Jumphost Outputs
# ========================================

output "jumphost_public_ip" {
  description = "Public IP address of jumphost (use this to SSH)"
  value       = module.compute.jumphost_public_ip
}

output "jumphost_private_ip" {
  description = "Private IP address of jumphost"
  value       = module.compute.jumphost_private_ip
}

output "jumphost_ssh_command" {
  description = "SSH command to connect to jumphost"
  value       = "ssh ubuntu@${module.compute.jumphost_public_ip}"
}

output "jumphost_password" {
  description = "Password for ubuntu user on jumphost"
  value       = module.compute.jumphost_password
  sensitive   = true
}

# ========================================
# PostgreSQL Cluster Outputs
# ========================================

output "postgres_instance_names" {
  description = "Names of PostgreSQL instances"
  value       = module.compute.postgres_instance_names
}

output "postgres_private_ips" {
  description = "Private IP addresses of PostgreSQL instances"
  value       = module.compute.postgres_private_ips
}

output "postgres_connection_info" {
  description = "Connection information for PostgreSQL instances"
  value = {
    for idx, name in module.compute.postgres_instance_names :
    name => {
      ip       = module.compute.postgres_private_ips[idx]
      ssh_user = "ubuntu"
      ssh_via  = "jumphost at ${module.compute.jumphost_public_ip}"
    }
  }
}

output "postgres_passwords" {
  description = "Passwords for ubuntu user on PostgreSQL VMs (indexed by instance)"
  value = {
    for idx, name in module.compute.postgres_instance_names :
    name => module.compute.postgres_passwords[idx]
  }
  sensitive = true
}

# ========================================
# Kubernetes Cluster Outputs
# ========================================
# Temporarily disabled - Kubernetes module commented out

# output "k8s_cluster_id" {
#   description = "Kubernetes cluster ID"
#   value       = module.kubernetes.cluster_id
# }
#
# output "k8s_cluster_name" {
#   description = "Kubernetes cluster name"
#   value       = module.kubernetes.cluster_name
# }
#
# output "k8s_master_count" {
#   description = "Number of Kubernetes master nodes"
#   value       = module.kubernetes.master_count
# }
#
# output "k8s_node_count" {
#   description = "Number of Kubernetes worker nodes"
#   value       = module.kubernetes.node_count
# }
#
# output "k8s_api_address" {
#   description = "Kubernetes API endpoint address"
#   value       = module.kubernetes.api_address
# }
#
# output "k8s_master_addresses" {
#   description = "Kubernetes master node addresses"
#   value       = module.kubernetes.master_addresses
# }
#
# output "k8s_node_addresses" {
#   description = "Kubernetes worker node addresses"
#   value       = module.kubernetes.node_addresses
# }
#
# output "k8s_kubeconfig_command" {
#   description = "Command to download kubeconfig for the cluster"
#   value       = module.kubernetes.kubeconfig_command
# }

# ========================================
# Summary Output
# ========================================

output "deployment_summary" {
  description = "Summary of deployed infrastructure"
  value       = <<-EOT
    ========================================
    Deployment Summary
    ========================================

    Jumphost:
      Public IP:  ${module.compute.jumphost_public_ip}
      Private IP: ${module.compute.jumphost_private_ip}
      SSH:        ssh ubuntu@${module.compute.jumphost_public_ip}

    PostgreSQL Cluster:
      Count:      ${var.postgres_count} instances
      IPs:        ${join(", ", module.compute.postgres_private_ips)}
      Network:    ${var.private_subnet_cidr} (private)

    Note: Kubernetes cluster module is currently disabled.
          To enable, update k8s_template_name in terraform.tfvars
          and uncomment the kubernetes module in main.tf

    Next Steps:
      1. SSH to jumphost:
         ssh ubuntu@${module.compute.jumphost_public_ip}

      2. Access PostgreSQL nodes via jumphost:
         ssh -J ubuntu@${module.compute.jumphost_public_ip} ubuntu@<postgres-ip>
    ========================================
  EOT
}
