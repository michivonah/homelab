# DEPENDENCY TRACK CONFIG

variable "dt-kubernetes-namespace" {
  description = "Kubernetes namespace to deploy dependency track into"
  type = string
}

variable "dt-version" {
  description = "Version of dependency track to deploy"
  type = string
  default = "5.2.1"
}

variable "app-hostname" {
  description = "Hostname (domain) to access the application eg. example.com"
  type = string
  #default = "example.com"
}

variable "dt-api-volume-size" {
  description = "The size of the PVC (persistent volume claim) to provision for the api servers shared storage."
  type = string
  default = "100Mi"
}

variable "dt-api-replicas" {
  description = "Amount of replicas for the dependency track api server"
  type = number
  default = 1
}

variable "dt-frontend-replicas" {
  description = "Amount of replicas for the dependency track frontend"
  type = number
  default = 2
}

# DB
variable "dt-postgres-version" {
  description = "Major version of PostgreSQL to deploy for dependency track"
  type = string
  default = "18"
}

variable "dt-db-volume-size" {
  description = "The size of the PVC (persistent volume claim) to provision for the PostgreSQL DB."
  type = string
  default = "300Mi"
}

variable "dt-db-name" {
  description = "Database name"
  type = string
  default = "dtrack"
}

variable "dt-db-username" {
  description = "Username for PostgreSQL"
  type = string
  default = "dtrack"
}

variable "db-password" {
  description = "Password for PostgreSQL DB (generate with `openssl rand --hex 32`)"
  type = string
  sensitive = true
}

variable "dt-db-replicas" {
  description = "Amount of replicas for the dependency track PostgreSQL DB"
  type = number
  default = 1
}