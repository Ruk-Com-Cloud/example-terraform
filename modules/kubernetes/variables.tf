variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cluster_name" {
  description = "Name for the Kubernetes cluster"
  type        = string
}

variable "template_name" {
  description = "Name of the Kubernetes cluster template"
  type        = string
}

variable "master_count" {
  description = "Number of master nodes"
  type        = number
}

variable "node_count" {
  description = "Number of worker nodes"
  type        = number
}

variable "master_flavor" {
  description = "Flavor for master nodes"
  type        = string
}

variable "worker_flavor" {
  description = "Flavor for worker nodes"
  type        = string
}

variable "keypair_name" {
  description = "SSH keypair name for cluster nodes"
  type        = string
}

variable "create_timeout" {
  description = "Cluster creation timeout in minutes"
  type        = number
  default     = 60
}
