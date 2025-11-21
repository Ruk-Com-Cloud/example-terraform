# Network Module

This module creates the network infrastructure for the Virtuozzo IaaS deployment.

## Features

- Private network and subnet
- Router with external gateway for internet access
- Security groups for jumphost and PostgreSQL cluster
- Configurable CIDR blocks and DNS settings

## Resources Created

- `openstack_networking_network_v2.private` - Private network
- `openstack_networking_subnet_v2.private` - Private subnet
- `openstack_networking_router_v2.main` - Router with external gateway
- `openstack_networking_router_interface_v2.private` - Router interface
- `openstack_compute_secgroup_v2.jumphost` - Jumphost security group
- `openstack_compute_secgroup_v2.postgres` - PostgreSQL security group

## Usage

```hcl
module "network" {
  source = "./modules/network"

  project_name          = "demo"
  environment           = "dev"
  external_network_name = "public"
  private_subnet_cidr   = "172.16.10.0/24"
  dns_nameservers       = ["8.8.8.8", "8.8.4.4"]
  allowed_ssh_cidr      = "0.0.0.0/0"
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| project_name | Project name for resource naming | string | - | yes |
| environment | Environment name (dev, staging, prod) | string | - | yes |
| external_network_name | Name of the external network | string | - | yes |
| private_subnet_cidr | CIDR block for private subnet | string | - | yes |
| dns_nameservers | List of DNS nameservers | list(string) | - | yes |
| allowed_ssh_cidr | CIDR allowed to SSH to jumphost | string | - | yes |

## Outputs

| Name | Description |
|------|-------------|
| private_network_id | ID of the private network |
| private_subnet_id | ID of the private subnet |
| private_subnet_cidr | CIDR block of the private subnet |
| router_id | ID of the router |
| external_network_id | ID of the external network |
| jumphost_security_group_name | Name of the jumphost security group |
| postgres_security_group_name | Name of the postgres security group |

## Security Groups

### Jumphost Security Group
- Inbound: SSH (22/tcp) from allowed_ssh_cidr
- Inbound: ICMP (ping)
- Outbound: All traffic

### PostgreSQL Security Group
- Inbound: SSH (22/tcp) from private subnet
- Inbound: PostgreSQL (5432/tcp) within same security group
- Inbound: ICMP (ping)
- Outbound: All traffic
