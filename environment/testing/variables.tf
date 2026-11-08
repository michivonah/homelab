# VARIABLES FOR TESTING ENVIRONMENT

# DEPENDENCY TRACK
variable "dt-app-hostname" {
  type = string
}

variable "dt-db-password" {
  type = string
  sensitive = true
}