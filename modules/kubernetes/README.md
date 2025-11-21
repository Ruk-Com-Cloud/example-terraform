# Kubernetes Module

This module creates a managed Kubernetes cluster using OpenStack Magnum (Container Infrastructure as a Service).

## Features

- Managed Kubernetes cluster via Magnum
- High Availability (HA) configuration support
- Configurable master and worker node counts
- Automatic load balancer for master nodes
- Customizable cluster templates and flavors

## Resources Created

- `openstack_containerinfra_cluster_v1.cluster` - Kubernetes cluster

## Usage

```hcl
module "kubernetes" {
  source = "./modules/kubernetes"

  project_name   = "demo"
  environment    = "dev"
  cluster_name   = "demo-k8s-cluster"
  template_name  = "kubernetes-v1.28.2"
  master_count   = 3
  node_count     = 3
  master_flavor  = "m1.medium"
  worker_flavor  = "m1.medium"
  keypair_name   = "my-keypair"
  create_timeout = 60
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| project_name | Project name for resource naming | string | - | yes |
| environment | Environment name | string | - | yes |
| cluster_name | Name for the Kubernetes cluster | string | - | yes |
| template_name | Kubernetes cluster template name | string | - | yes |
| master_count | Number of master nodes | number | - | yes |
| node_count | Number of worker nodes | number | - | yes |
| master_flavor | Flavor for master nodes | string | - | yes |
| worker_flavor | Flavor for worker nodes | string | - | yes |
| keypair_name | SSH keypair name for cluster nodes | string | - | yes |
| create_timeout | Cluster creation timeout (minutes) | number | 60 | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_id | Kubernetes cluster ID |
| cluster_name | Kubernetes cluster name |
| cluster_uuid | Kubernetes cluster UUID |
| api_address | Kubernetes API endpoint address |
| master_addresses | Kubernetes master node addresses |
| node_addresses | Kubernetes worker node addresses |
| master_count | Number of master nodes |
| node_count | Number of worker nodes |
| kubeconfig_command | Command to download kubeconfig |

## High Availability

For HA setup:
- Use odd number of master nodes (3, 5, 7, etc.)
- Load balancer is automatically created in front of masters
- Minimum recommended: 3 masters for production

## Cluster Templates

Check available templates in your environment:
```bash
openstack coe cluster template list
```

Templates define:
- Kubernetes version
- Container runtime (Docker, containerd)
- Network driver (Flannel, Calico)
- Volume driver (Cinder)
- DNS provider

## Getting Kubeconfig

After cluster creation:
```bash
# Download kubeconfig
openstack coe cluster config <cluster-name>

# Set KUBECONFIG
export KUBECONFIG=./config

# Verify access
kubectl get nodes
```

## Cluster Lifecycle

### Creation Time
- Typical creation time: 15-30 minutes
- HA clusters may take longer due to load balancer setup

### Scaling
To scale the cluster, update `node_count` and run `terraform apply`.

### Deletion
Cluster deletion is handled automatically by `terraform destroy`.
