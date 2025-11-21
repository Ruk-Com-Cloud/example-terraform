output "keypair_name" {
  description = "Name of the SSH keypair"
  value       = openstack_compute_keypair_v2.main.name
}

output "internal_public_key" {
  description = "Internal SSH public key for inter-compute communication"
  value       = tls_private_key.internal.public_key_openssh
}

output "internal_private_key" {
  description = "Internal SSH private key (deployed to jumphost)"
  value       = tls_private_key.internal.private_key_openssh
  sensitive   = true
}

output "jumphost_password" {
  description = "Password for ubuntu user on jumphost"
  value       = random_password.jumphost.result
  sensitive   = true
}

output "postgres_passwords" {
  description = "Passwords for ubuntu user on PostgreSQL VMs"
  value       = random_password.postgres[*].result
  sensitive   = true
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
  description = "Public IP of the jumphost (floating IP)"
  value       = openstack_networking_floatingip_v2.jumphost.address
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
