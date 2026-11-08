# DEPENDENCY TRACK CONFIG
variable "app-hostname" {
  description = "Hostname (domain) to access the application eg. example.com"
  type = string
  #default = "example.com"
}

variable "db-password" {
  description = "Password for PostgreSQL DB (generate with `openssl rand --hex 32`)"
  type = string
  sensitive = true
}