output "private_network_id" {
  description = "ID of the private network"
  value       = openstack_networking_network_v2.private.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = openstack_networking_subnet_v2.private.id
}

output "private_subnet_cidr" {
  description = "CIDR block of the private subnet"
  value       = openstack_networking_subnet_v2.private.cidr
}

output "router_id" {
  description = "ID of the router"
  value       = openstack_networking_router_v2.main.id
}

output "external_network_id" {
  description = "ID of the external network"
  value       = data.openstack_networking_network_v2.external.id
}

output "jumphost_security_group_name" {
  description = "Name of the jumphost security group"
  value       = openstack_compute_secgroup_v2.jumphost.name
}

output "postgres_security_group_name" {
  description = "Name of the postgres security group"
  value       = openstack_compute_secgroup_v2.postgres.name
}
