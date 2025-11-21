# ========================================
# Data Sources
# ========================================

data "openstack_images_image_v2" "ubuntu" {
  name        = var.image_name
  most_recent = true
}

# ========================================
# SSH Key Pairs
# ========================================

# Main keypair for external access
resource "openstack_compute_keypair_v2" "main" {
  name       = "${var.project_name}-${var.environment}-keypair"
  public_key = file(var.public_key_path)
}

# Internal keypair for jumphost -> compute communication
resource "tls_private_key" "internal" {
  algorithm = "ED25519"
}

# ========================================
# Random Passwords
# ========================================

# Random password for jumphost ubuntu user
resource "random_password" "jumphost" {
  length  = 24
  special = true
}

# Random passwords for PostgreSQL VMs ubuntu user
resource "random_password" "postgres" {
  count   = var.postgres_count
  length  = 24
  special = true
}

# ========================================
# Jumphost
# ========================================

resource "openstack_compute_instance_v2" "jumphost" {
  name            = "${var.project_name}-${var.environment}-jumphost"
  flavor_name     = var.jumphost_flavor
  key_pair        = openstack_compute_keypair_v2.main.name
  security_groups = [var.jumphost_security_group_name]
  user_data       = base64encode(templatefile("${path.module}/cloud-init-jumphost.yaml", {
    internal_private_key = tls_private_key.internal.private_key_openssh
    internal_public_key  = tls_private_key.internal.public_key_openssh
    ubuntu_password      = random_password.jumphost.result
  }))

  block_device {
    uuid                  = data.openstack_images_image_v2.ubuntu.id
    source_type           = "image"
    destination_type      = "volume"
    boot_index            = 0
    delete_on_termination = true
    volume_size           = 20
  }

  network {
    uuid = var.private_network_id
  }

  metadata = {
    environment = var.environment
    role        = "jumphost"
    project     = var.project_name
  }
}

# ========================================
# Floating IP for Jumphost
# ========================================

resource "openstack_networking_floatingip_v2" "jumphost" {
  pool = var.floating_ip_pool
}

resource "openstack_compute_floatingip_associate_v2" "jumphost" {
  floating_ip = openstack_networking_floatingip_v2.jumphost.address
  instance_id = openstack_compute_instance_v2.jumphost.id
}

# ========================================
# PostgreSQL Cluster VMs
# ========================================

resource "openstack_compute_instance_v2" "postgres" {
  count           = var.postgres_count
  name            = "${var.project_name}-${var.environment}-postgres-${count.index + 1}"
  flavor_name     = var.postgres_flavor
  key_pair        = openstack_compute_keypair_v2.main.name
  security_groups = [var.postgres_security_group_name]
  user_data       = base64encode(templatefile("${path.module}/cloud-init-compute.yaml", {
    internal_public_key = tls_private_key.internal.public_key_openssh
    ubuntu_password     = random_password.postgres[count.index].result
  }))

  block_device {
    uuid                  = data.openstack_images_image_v2.ubuntu.id
    source_type           = "image"
    destination_type      = "volume"
    boot_index            = 0
    delete_on_termination = true
    volume_size           = 40
  }

  network {
    uuid = var.private_network_id
  }

  metadata = {
    environment = var.environment
    role        = "postgres"
    project     = var.project_name
    instance    = count.index + 1
  }
}
