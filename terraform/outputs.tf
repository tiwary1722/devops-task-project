# --- Application Endpoints ---

output "A_App_Access_Command" {
  value = "minikube service node-app-service --url -n ${var.app_namespace}"
  description = "App ko browser mein kholne ke liye ye command chalao."
}

# --- Monitoring Endpoints ---

output "B_Grafana_Access_Command" {
  value = "kubectl port-forward svc/prometheus-grafana 3000:80 -n ${var.monitoring_namespace}"
  description = "Run this and open http://localhost:3000 (User: admin, Pass: prom-operator)"
}

# --- Logging Endpoints ---

output "C_Kibana_Access_Command" {
  value = "kubectl port-forward svc/kibana 5601:5601 -n ${var.logging_namespace}"
  description = "Run this and open http://localhost:5601 to see logs."
}

output "D_Elasticsearch_Health_Check" {
  value = "kubectl exec -it elasticsearch-0 -n ${var.logging_namespace} -- curl localhost:9200/_cat/indices?v"
  description = "Check if Fluentd is sending logs to Elasticsearch."
}

# --- HPA Status ---

output "E_HPA_Status_Check" {
  value = "kubectl get hpa -n ${var.app_namespace}"
  description = "Monitor auto-scaling status."
}