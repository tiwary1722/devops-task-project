# Application configuration
variable "app_namespace" {
  description = "Namespace for Node.js App"
  default     = "app-space"
}

variable "app_replicas" {
  description = "Number of initial replicas"
  default     = 3
}

# Docker configuration
variable "docker_image" {
  description = "Docker image for the Node.js app"
  default     = "your-dockerhub-username/node-app:v1" # Ise apne image name se badal dena
}

# Monitoring configuration
variable "monitoring_namespace" {
  description = "Namespace for Prometheus and Grafana"
  default     = "monitoring"
}

# Logging configuration
variable "logging_namespace" {
  description = "Namespace for EFK Stack"
  default     = "logging"
}

variable "es_memory_limit" {
  description = "Memory limit for Elasticsearch"
  default     = "1Gi"
}