# 1. NAMESPACE: Logging ke liye alag jagah
resource "kubernetes_namespace" "logging_ns" {
  metadata {
    name = "logging"
  }
}

# 2. ELASTICSEARCH: StatefulSet (Data store karne ke liye)
resource "kubernetes_stateful_set" "elasticsearch" {
  metadata {
    name      = "elasticsearch"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
  spec {
    service_name = "elasticsearch"
    replicas     = 1
    selector {
      match_labels = { app = "elasticsearch" }
    }
    template {
      metadata {
        labels = { app = "elasticsearch" }
      }
      spec {
        container {
          name  = "elasticsearch"
          image = "docker.elastic.co/elasticsearch/elasticsearch:7.17.3"
          
          env {
            name  = "discovery.type"
            value = "single-node"
          }
          env {
            name  = "ES_JAVA_OPTS"
            value = "-Xms512m -Xmx512m" # Minikube memory fix
          }

          port {
            container_port = 9200
            name           = "rest"
          }

          resources {
            limits = { memory = "1Gi" }
            requests = { memory = "512Mi" }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "elasticsearch_svc" {
  metadata {
    name      = "elasticsearch"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
  spec {
    selector = { app = "elasticsearch" }
    port {
      port        = 9200
      target_port = 9200
    }
  }
}

# 3. FLUENTD: RBAC aur DaemonSet (Logs collect karne ke liye)
resource "kubernetes_service_account" "fluentd" {
  metadata {
    name      = "fluentd"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
}

resource "kubernetes_cluster_role" "fluentd_role" {
  metadata { name = "fluentd-role" }
  rule {
    api_groups = [""]
    resources  = ["pods", "namespaces"]
    verbs      = ["get", "list", "watch"]
  }
}

resource "kubernetes_cluster_role_binding" "fluentd_binding" {
  metadata { name = "fluentd-binding" }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.fluentd_role.metadata[0].name
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.fluentd.metadata[0].name
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
}

resource "kubernetes_daemonset" "fluentd" {
  metadata {
    name      = "fluentd"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
  spec {
    selector { match_labels = { name = "fluentd" } }
    template {
      metadata { labels = { name = "fluentd" } }
      spec {
        service_account_name = kubernetes_service_account.fluentd.metadata[0].name
        container {
          name  = "fluentd"
          image = "fluent/fluentd-kubernetes-daemonset:v1.14-debian-elasticsearch7-1"
          env {
            name  = "FLUENT_ELASTICSEARCH_HOST"
            value = "elasticsearch"
          }
          env {
            name  = "FLUENT_ELASTICSEARCH_PORT"
            value = "9200"
          }
          volume_mount {
            name       = "varlog"
            mount_path = "/var/log"
          }
          volume_mount {
            name       = "varlibdockercontainers"
            mount_path = "/var/lib/docker/containers"
            read_only  = true
          }
        }
        volume {
          name = "varlog"
          host_path { path = "/var/log" }
        }
        volume {
          name = "varlibdockercontainers"
          host_path { path = "/var/lib/docker/containers" }
        }
      }
    }
  }
}

# 4. KIBANA: UI (Logs dekhne ke liye)
resource "kubernetes_deployment" "kibana" {
  metadata {
    name      = "kibana"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
  spec {
    replicas = 1
    selector { match_labels = { app = "kibana" } }
    template {
      metadata { labels = { app = "kibana" } }
      spec {
        container {
          name  = "kibana"
          image = "docker.elastic.co/kibana/kibana:7.17.3"
          env {
            name  = "ELASTICSEARCH_HOSTS"
            value = "http://elasticsearch:9200"
          }
          port { container_port = 5601 }
        }
      }
    }
  }
}

resource "kubernetes_service" "kibana_svc" {
  metadata {
    name      = "kibana"
    namespace = kubernetes_namespace.logging_ns.metadata[0].name
  }
  spec {
    selector = { app = "kibana" }
    port {
      port        = 5601
      target_port = 5601
    }
    type = "NodePort"
  }
}