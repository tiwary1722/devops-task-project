# devop# End-to-End DevOps Observability Project (EFK + Prometheus)

This project automates the deployment of a scalable Node.js microservice on **Minikube** using **Terraform**. It includes a full observability stack for monitoring and logging.

## 🚀 Features
- **App:** Node.js Express app with `/health` and `/metrics` endpoints.
- **Scaling:** HPA (Horizontal Pod Autoscaler) configured to scale between 3-6 replicas.
- **Monitoring:** Prometheus and Grafana via Helm Provider.
- **Logging:** Centralized EFK Stack (Elasticsearch, Fluentd, Kibana).
- **Automation:** GitHub Actions CI/CD pipeline and Terraform (IaC).

## 📂 Structure
- `/app`: Application source code and Dockerfile.
- `/terraform`: Infrastructure as Code (main.tf, monitoring.tf, logging.tf).
- `.github/workflows`: CI/CD pipeline automation.

## 🛠️ How to Run
1. **Start Minikube:**
   ```bash
   minikube start --memory 8192 --cpus 4
   minikube addons enable metrics-servers-task-projectsdevops