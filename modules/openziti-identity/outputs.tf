output "jwt_enrollment_token" {
  value = ziti_identity.identity.enrollment_token
  sensitive = true
}