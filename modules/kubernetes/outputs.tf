output "cluster_id" {
  description = "Kubernetes cluster ID"
  value       = openstack_containerinfra_cluster_v1.cluster.id
}

output "cluster_name" {
  description = "Kubernetes cluster name"
  value       = openstack_containerinfra_cluster_v1.cluster.name
}

output "cluster_uuid" {
  description = "Kubernetes cluster UUID"
  value       = openstack_containerinfra_cluster_v1.cluster.uuid
}

output "api_address" {
  description = "Kubernetes API endpoint address"
  value       = openstack_containerinfra_cluster_v1.cluster.api_address
}

output "master_addresses" {
  description = "Kubernetes master node addresses"
  value       = openstack_containerinfra_cluster_v1.cluster.master_addresses
}

output "node_addresses" {
  description = "Kubernetes worker node addresses"
  value       = openstack_containerinfra_cluster_v1.cluster.node_addresses
}

output "master_count" {
  description = "Number of master nodes"
  value       = openstack_containerinfra_cluster_v1.cluster.master_count
}

output "node_count" {
  description = "Number of worker nodes"
  value       = openstack_containerinfra_cluster_v1.cluster.node_count
}

output "kubeconfig_command" {
  description = "Command to download kubeconfig"
  value       = "openstack coe cluster config ${openstack_containerinfra_cluster_v1.cluster.name}"
}
