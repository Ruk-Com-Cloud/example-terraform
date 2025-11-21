variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "public_key_path" {
  description = "Path to SSH public key"
  type        = string
}

variable "image_name" {
  description = "OS image name for VMs"
  type        = string
}

variable "jumphost_flavor" {
  description = "Flavor for jumphost VM"
  type        = string
}

variable "postgres_flavor" {
  description = "Flavor for PostgreSQL VMs"
  type        = string
}

variable "postgres_count" {
  description = "Number of PostgreSQL instances"
  type        = number
}

variable "private_network_id" {
  description = "ID of the private network"
  type        = string
}

variable "jumphost_security_group_name" {
  description = "Name of the jumphost security group"
  type        = string
}

variable "postgres_security_group_name" {
  description = "Name of the postgres security group"
  type        = string
}

variable "floating_ip_pool" {
  description = "Name of the floating IP pool (network name for floating IPs)"
  type        = string
}
