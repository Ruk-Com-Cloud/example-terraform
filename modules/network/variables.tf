variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "external_network_name" {
  description = "Name of the external network for floating IPs (leave empty to auto-detect)"
  type        = string
  default     = ""
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
}

variable "dns_nameservers" {
  description = "List of DNS nameservers"
  type        = list(string)
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH to jumphost"
  type        = string
}
