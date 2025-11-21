# Compute Module

This module creates compute resources including VMs, SSH keypairs, and floating IPs.

## Features

- SSH keypair management
- Jumphost VM with public IP access
- PostgreSQL cluster VMs on private network
- Configurable instance counts and flavors
- Automatic metadata tagging

## Resources Created

- `openstack_compute_keypair_v2.main` - SSH keypair
- `openstack_compute_instance_v2.jumphost` - Jumphost VM
- `openstack_networking_floatingip_v2.jumphost` - Floating IP for jumphost
- `openstack_compute_floatingip_associate_v2.jumphost` - Float IP association
- `openstack_compute_instance_v2.postgres` - PostgreSQL VMs (count-based)

## Usage

```hcl
module "compute" {
  source = "./modules/compute"

  project_name                  = "demo"
  environment                   = "dev"
  public_key_path               = "~/.ssh/id_rsa.pub"
  image_name                    = "Ubuntu 24.04"
  jumphost_flavor               = "m1.small"
  postgres_flavor               = "m1.medium"
  postgres_count                = 3
  private_network_id            = module.network.private_network_id
  jumphost_security_group_name  = module.network.jumphost_security_group_name
  postgres_security_group_name  = module.network.postgres_security_group_name
  external_network_name         = "public"
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| project_name | Project name for resource naming | string | - | yes |
| environment | Environment name | string | - | yes |
| public_key_path | Path to SSH public key | string | - | yes |
| image_name | OS image name for VMs | string | - | yes |
| jumphost_flavor | Flavor for jumphost VM | string | - | yes |
| postgres_flavor | Flavor for PostgreSQL VMs | string | - | yes |
| postgres_count | Number of PostgreSQL instances | number | - | yes |
| private_network_id | ID of the private network | string | - | yes |
| jumphost_security_group_name | Jumphost security group name | string | - | yes |
| postgres_security_group_name | PostgreSQL security group name | string | - | yes |
| external_network_name | External network name for floating IPs | string | - | yes |

## Outputs

| Name | Description |
|------|-------------|
| keypair_name | Name of the SSH keypair |
| jumphost_id | ID of the jumphost instance |
| jumphost_private_ip | Private IP of the jumphost |
| jumphost_public_ip | Public IP of the jumphost |
| postgres_instance_ids | IDs of PostgreSQL instances |
| postgres_instance_names | Names of PostgreSQL instances |
| postgres_private_ips | Private IPs of PostgreSQL instances |

## Instance Metadata

All instances are tagged with metadata:
- `environment`: Environment name
- `project`: Project name
- `role`: Instance role (jumphost or postgres)
- `instance`: Instance number (PostgreSQL only)
