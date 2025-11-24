# OpenStack Authentication
variable "auth_url" {
  description = "OpenStack authentication URL (Keystone endpoint)"
  type        = string
}

variable "user_name" {
  description = "IaaS user name for OpenStack authentication"
  type        = string
  sensitive   = true
}

variable "password" {
  description = "IaaS user password for OpenStack authentication"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "Your VHI domain name"
  type        = string
  default     = "ruk-com"
}

variable "tenant_name" {
  description = "Your VHI project name"
  type        = string
  default     = "terraform-demo"
}

variable "region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

# Project Configuration
variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# SSH Configuration
variable "public_key_path" {
  description = "Path to SSH public key file"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

# Network Configuration
variable "external_network_name" {
  description = "Name of the external network for floating IPs (leave empty to auto-detect)"
  type        = string
  default     = ""
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
  default     = "172.16.10.0/24"
}

variable "dns_nameservers" {
  description = "List of DNS nameservers for the private subnet"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH to jumphost (0.0.0.0/0 for anywhere)"
  type        = string
  default     = "0.0.0.0/0"
}

# Compute Configuration
variable "image_name" {
  description = "OS image name for VMs"
  type        = string
  default     = "Ubuntu 24.04"
}

variable "jumphost_flavor" {
  description = "Flavor (size) for jumphost VM"
  type        = string
  default     = "m1.small"
}

variable "postgres_flavor" {
  description = "Flavor (size) for PostgreSQL VMs"
  type        = string
  default     = "m1.medium"
}

variable "postgres_count" {
  description = "Number of PostgreSQL instances (must be odd for HA)"
  type        = number
  default     = 3

  validation {
    condition     = var.postgres_count >= 3 && var.postgres_count % 2 == 1
    error_message = "PostgreSQL count must be odd and >= 3 for proper HA setup"
  }
}

# Kubernetes Configuration
variable "k8s_cluster_name" {
  description = "Name for the Kubernetes cluster"
  type        = string
  default     = "demo-k8s-cluster"
}

variable "k8s_template_name" {
  description = "Name of the Kubernetes cluster template (check with 'openstack coe cluster template list')"
  type        = string
  default     = "kubernetes-v1.28.2"
}

variable "k8s_master_count" {
  description = "Number of Kubernetes master nodes (odd number for HA)"
  type        = number
  default     = 3

  validation {
    condition     = var.k8s_master_count >= 1 && var.k8s_master_count % 2 == 1
    error_message = "Master count must be odd number (1, 3, 5, etc.) for HA"
  }
}

variable "k8s_node_count" {
  description = "Number of Kubernetes worker nodes"
  type        = number
  default     = 3

  validation {
    condition     = var.k8s_node_count >= 1
    error_message = "Node count must be at least 1"
  }
}

variable "k8s_master_flavor" {
  description = "Flavor for Kubernetes master nodes"
  type        = string
  default     = "m1.medium"
}

variable "k8s_worker_flavor" {
  description = "Flavor for Kubernetes worker nodes"
  type        = string
  default     = "m1.medium"
}

variable "k8s_keypair_name" {
  description = "SSH keypair name for Kubernetes cluster nodes (if empty, uses main keypair)"
  type        = string
  default     = ""
}
