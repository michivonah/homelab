variable "identity_name" {
  description = "The name of the identity"
  type = string
}

variable "role_attributes" {
  description = "Role attributes of the identity"
  type = set(string)
}

variable "is_admin" {
  description = "Does the identity have admin privileges?"
  type = bool
  default = false
}