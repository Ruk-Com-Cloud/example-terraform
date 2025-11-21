output "keypair_name" {
  description = "Name of the SSH keypair"
  value       = openstack_compute_keypair_v2.main.name
}

output "jumphost_id" {
  description = "ID of the jumphost instance"
  value       = openstack_compute_instance_v2.jumphost.id
}

output "jumphost_private_ip" {
  description = "Private IP of the jumphost"
  value       = openstack_compute_instance_v2.jumphost.access_ip_v4
}

output "jumphost_public_ip" {
  description = "Public IP of the jumphost (floating IP disabled - showing private IP)"
  value       = openstack_compute_instance_v2.jumphost.access_ip_v4
  # value       = openstack_networking_floatingip_v2.jumphost.address  # Uncomment when floating IP is enabled
}

output "postgres_instance_ids" {
  description = "IDs of PostgreSQL instances"
  value       = openstack_compute_instance_v2.postgres[*].id
}

output "postgres_instance_names" {
  description = "Names of PostgreSQL instances"
  value       = openstack_compute_instance_v2.postgres[*].name
}

output "postgres_private_ips" {
  description = "Private IPs of PostgreSQL instances"
  value       = openstack_compute_instance_v2.postgres[*].access_ip_v4
}
