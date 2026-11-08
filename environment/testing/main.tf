module "dependency-track" {
  source = "../../modules/dependency-track"

  app-hostname = var.dt-app-hostname
  db-password = var.dt-db-password
}