# Is file mein providers mat likho, kyunki wo main.tf mein pehle se hain.
# Sirf resource wala part rakho.

resource "helm_release" "prometheus_stack" {
  name             = "prometheus"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true
  timeout          = 900
  wait             = false

  # Grafana Settings
  set {
    name  = "grafana.enabled"
    value = "true"
  }

  set {
    name  = "grafana.service.type"
    value = "NodePort"
  }

  # Resource Optimization
  set {
    name  = "prometheus.prometheusSpec.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues"
    value = "false"
  }

  # Admin Password
  set {
    name  = "grafana.adminPassword"
    value = "admin123" 
  }
}