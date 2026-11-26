output "jwt_enrollment_token" {
  value = ziti_identity.this.enrollment_token
  sensitive = true
}

output "id" {
  value = ziti_identity.this.id
}