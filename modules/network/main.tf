# ========================================
# Data Sources
# ========================================

data "openstack_networking_network_v2" "external" {
  name     = var.external_network_name
  external = true
}

# ========================================
# Private Network
# ========================================

resource "openstack_networking_network_v2" "private" {
  name           = "${var.project_name}-${var.environment}-private-network"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "private" {
  name            = "${var.project_name}-${var.environment}-private-subnet"
  network_id      = openstack_networking_network_v2.private.id
  cidr            = var.private_subnet_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers

  allocation_pool {
    start = cidrhost(var.private_subnet_cidr, 10)
    end   = cidrhost(var.private_subnet_cidr, 200)
  }
}

# ========================================
# Router
# ========================================

resource "openstack_networking_router_v2" "main" {
  name                = "${var.project_name}-${var.environment}-router"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "private" {
  router_id = openstack_networking_router_v2.main.id
  subnet_id = openstack_networking_subnet_v2.private.id
}

# ========================================
# Security Groups
# ========================================

resource "openstack_compute_secgroup_v2" "jumphost" {
  name        = "${var.project_name}-${var.environment}-jumphost-sg"
  description = "Security group for jumphost with SSH access"

  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = var.allowed_ssh_cidr
  }

  rule {
    from_port   = -1
    to_port     = -1
    ip_protocol = "icmp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = 1
    to_port     = 65535
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = 1
    to_port     = 65535
    ip_protocol = "udp"
    cidr        = "0.0.0.0/0"
  }
}

resource "openstack_compute_secgroup_v2" "postgres" {
  name        = "${var.project_name}-${var.environment}-postgres-sg"
  description = "Security group for PostgreSQL cluster"

  rule {
    from_port   = 5432
    to_port     = 5432
    ip_protocol = "tcp"
    self        = true
  }

  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = var.private_subnet_cidr
  }

  rule {
    from_port   = -1
    to_port     = -1
    ip_protocol = "icmp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = 1
    to_port     = 65535
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = 1
    to_port     = 65535
    ip_protocol = "udp"
    cidr        = "0.0.0.0/0"
  }
}
