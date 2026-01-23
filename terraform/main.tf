# 1. PROVIDERS
terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }
  }
}

# Kubernetes ko batana ki config kahan hai
provider "kubernetes" {
  config_path = "~/.kube/config"
}

# Helm ko bhi vahi rasta dikhana zaroori hai
provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

# 2. NAMESPACE
resource "kubernetes_namespace" "app_ns" {
  metadata {
    name = "app-space"
  }
}

# 3. CONFIGMAP
resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "app-config"
    namespace = kubernetes_namespace.app_ns.metadata[0].name
  }
  data = {
    GREETING_MESSAGE = "Hello from DevOps Interview!"
  }
}

# 4. DEPLOYMENT
resource "kubernetes_deployment" "node_app" {
  metadata {
    name      = "node-app"
    namespace = kubernetes_namespace.app_ns.metadata[0].name
    labels = { app = "node-app" }
  }

  spec {
    replicas = 3 
    selector {
      match_labels = { app = "node-app" }
    }
    template {
      metadata {
        labels = { app = "node-app" }
      }
      spec {
        container {
          image             = "node-app:v4"
          image_pull_policy = "Never"
          name              = "node-app"
          
          port { container_port = 8080 }

          env {
            name = "GREETING_MESSAGE"
            value_from {
              config_map_key_ref {
                name = kubernetes_config_map.app_config.metadata[0].name
                key  = "GREETING_MESSAGE"
              }
            }
          }

          resources {
            requests = { cpu = "100m", memory = "128Mi" }
            limits   = { cpu = "200m", memory = "256Mi" }
          }
        }
      }
    }
  }
}

# 5. SERVICE
resource "kubernetes_service" "node_app_service" {
  metadata {
    name      = "node-app-service"
    namespace = kubernetes_namespace.app_ns.metadata[0].name
  }
  spec {
    selector = { app = "node-app" }
    type     = "NodePort"
    port {
      port        = 80
      target_port = 8080
      node_port   = 30007
    }
  }
}

# 6. HPA
resource "kubernetes_horizontal_pod_autoscaler" "app_hpa" {
  metadata {
    name      = "node-app-hpa"
    namespace = kubernetes_namespace.app_ns.metadata[0].name
  }
  spec {
    max_replicas = 6
    min_replicas = 3
    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = kubernetes_deployment.node_app.metadata[0].name
    }
    target_cpu_utilization_percentage = 70
  }
}