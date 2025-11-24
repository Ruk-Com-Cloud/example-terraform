provider "openstack" {
  auth_url         = var.auth_url
  user_name        = var.user_name
  password         = var.password
  domain_name      = var.domain_name
  tenant_name      = var.tenant_name
  region           = var.region
}
provider "aws" {
  region = "vthai01"
}