locals {
  namespaces = [
    "dev", "qa", "staging", "prod",
    "team1", "team2", "team3",
    "test1", "test2", "sandbox"
  ]
}

resource "kubernetes_namespace_v1" "ns" {
  for_each = toset(local.namespaces)

  metadata {
    name = each.value
  }
}

resource "kubernetes_config_map_v1" "app_config" {
  count = var.create_config ? 1 : 0

  metadata {
    name      = "app-config"
    namespace = "dev"
  }

  data = {
    ENV      = "dev"
    APP_NAME = "nginx-demo"
  }
}

resource "kubernetes_pod_v1" "nginx_pod" {
  metadata {
    name      = "nginx-pod"
    namespace = "dev"
  }

  spec {
    container {
      name  = "nginx"
      image = "nginx:latest"

      dynamic "env" {
        for_each = var.create_config ? [1] : []
        content {
          name = "ENV"
          value_from {
            config_map_key_ref {
              name = kubernetes_config_map_v1.app_config[0].metadata[0].name
              key  = "ENV"
            }
          }
        }
      }
    }
  }
}