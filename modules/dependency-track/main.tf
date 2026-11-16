terraform {
  required_providers {
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = "3.4.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

# NAMESPACE
resource "kubernetes_namespace_v1" "dependency-track" {
  metadata {
    name = var.dt-kubernetes-namespace
  }
}

# DB
resource "kubernetes_secret_v1" "db-credentials" {
  metadata {
    name = "db-credentials"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  type = "Opaque"
  data = {
    POSTGRES_DB = var.dt-db-name
    POSTGRES_USER = var.dt-db-username
    POSTGRES_PASSWORD = var.dt-db-password
  }
}

resource "kubernetes_persistent_volume_claim_v1" "db-pvc" {
  metadata {
    name = "db-pvc"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        "storage" = var.dt-db-volume-size
      }
    }
  }
}

resource "kubernetes_stateful_set_v1" "db" {
  metadata {
    name = "db"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
    labels = {
      app = "db"
    }
  }
  spec {
    service_name = kubernetes_service_v1.db-psql.metadata.0.name

    replicas = var.dt-db-replicas
    selector {
      match_labels = {
        app = "db"
      }
    }

    template {
      metadata {
        labels = {
          app = "db"
        }
      }

      spec {
        container {
          image = "docker.io/postgres:${var.dt-postgres-version}-alpine"
          name = "db"

          env {
            name = "PGDATA"
            value = "/var/lib/postgresql/${var.dt-postgres-version}/docker/data"
          }

          env_from {
            secret_ref {
              name = "db-credentials"
            }
          }

          volume_mount {
            name = "db-data"
            mount_path = "/var/lib/postgresql/${var.dt-postgres-version}/docker"
          }

          readiness_probe {
            exec {
              command = ["/bin/sh", "-c", "pg_isready -U '$POSTGRES_USER' -d '$POSTGRES_DB'"]
            }
            initial_delay_seconds = 10
            period_seconds = 5
          }

          liveness_probe {
            exec {
              command = ["/bin/sh", "-c", "pg_isready -U '$POSTGRES_USER' -d '$POSTGRES_DB'"]
            }
            initial_delay_seconds = 30
            period_seconds = 10
          }
        }

        volume {
          name = "db-data"
          persistent_volume_claim {
            claim_name = "db-pvc"
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "db-psql" {
  metadata {
    name = "db-psql"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  spec {
    selector = {
      app = "db"
    }

    type = "ClusterIP"

    port {
      name = "psql"
      port = 5432
      target_port = 5432
    }
  }
}

# API Server
resource "kubernetes_persistent_volume_claim_v1" "api-server-pvc" {
  metadata {
    name = "api-server-pvc"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        "storage" = var.dt-api-volume-size
      }
    }
  }
}

resource "kubernetes_deployment_v1" "api-server" {
  metadata {
    name = "api-server"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
    labels = {
      app = "api"
    }
  }
  spec {
    replicas = var.dt-api-replicas
    selector {
      match_labels = {
        app = "api"
      }
    }

    template {
      metadata {
        labels = {
          app = "api"
        }
      }

      spec {
        container {
          image = "ghcr.io/dependencytrack/apiserver:${var.dt-version}"
          name = "api-server"

          env {
            name = "DT_DATASOURCE_URL"
            value = "jdbc:postgresql://${kubernetes_service_v1.db-psql.metadata.0.name}:5432/${kubernetes_secret_v1.db-credentials.data.POSTGRES_DB}"
          }

          env {
            name = "DT_DATASOURCE_USERNAME"
            value = kubernetes_secret_v1.db-credentials.data.POSTGRES_USER
          }

          env {
            name = "DT_DATASOURCE_PASSWORD"
            value = kubernetes_secret_v1.db-credentials.data.POSTGRES_PASSWORD
          }

          volume_mount {
            name = "api-data"
            mount_path = "/data"
          }
        }

        volume {
          name = "api-data"
          persistent_volume_claim {
            claim_name = "api-server-pvc"
          }
        }

        security_context {
          fs_group = 1000 # Required to prevent permissions errors caused by a non-root user in the container
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "api-server-http" {
  metadata {
    name = "api-server-http"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  spec {
    selector = {
      app = kubernetes_deployment_v1.api-server.metadata.0.labels.app
    }

    type = "ClusterIP"

    port {
      name = "http"
      port = 8080
      target_port = 8080
    }
  }
}


# Frontend
resource "kubernetes_deployment_v1" "frontend" {
  metadata {
    name = "frontend"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
    labels = {
      app = "frontend"
    }
  }
  spec {
    replicas = var.dt-frontend-replicas
    selector {
      match_labels = {
        app = "frontend"
      }
    }

    template {
      metadata {
        labels = {
          app = "frontend"
        }
      }

      spec {
        container {
          image = "ghcr.io/dependencytrack/frontend:${var.dt-version}"
          name = "frontend"

          env {
            name = "API_BASE_URL"
            value = "https://${var.dt-app-hostname}"
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "frontend-http" {
  metadata {
    name = "frontend-http"
    namespace = kubernetes_namespace_v1.dependency-track.metadata.0.name
  }

  spec {
    selector = {
      app = kubernetes_deployment_v1.frontend.metadata.0.labels.app
    }

    type = "ClusterIP"

    port {
      name = "http"
      port = 8080
      target_port = 8080
    }
  }
}

# Ingress
resource "kubernetes_manifest" "app-ingress" {
  manifest = {
    "apiVersion" = "traefik.io/v1alpha1"
    "kind" = "IngressRoute"
    "metadata" = {
      "name" = "app-ingress"
      "namespace" = kubernetes_namespace_v1.dependency-track.metadata.0.name
    }
    "spec" = {
      "entryPoints" = ["web", "websecure"]
      "routes" = [
        {
          "match" = "Host(`${var.dt-app-hostname}`)"
          "kind" = "Rule"
          "services" = [
            {
              "name" = kubernetes_service_v1.frontend-http.metadata.0.name
              "port" = kubernetes_service_v1.frontend-http.spec[0].port[0].port
            }
          ]
        },
        {
          "match" = "Host(`${var.dt-app-hostname}`) && PathPrefix(`/api`)"
          "kind" = "Rule"
          "services" = [
            {
              "name" = kubernetes_service_v1.api-server-http.metadata.0.name
              "port" = kubernetes_service_v1.api-server-http.spec[0].port[0].port
            }
          ]
        },
      ]
    }
  }
}

# Resources:
# https://raw.githubusercontent.com/DependencyTrack/docs/refs/heads/main/docs/tutorials/docker-compose.quickstart.yml