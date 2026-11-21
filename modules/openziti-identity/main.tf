resource "ziti_identity" "identity" {
  name = var.identity_name
  role_attributes = var.role_attributes
  is_admin = var.is_admin
}