#!/bin/bash
set -e
echo "Starting Minikube & Kubernetes resources..."
minikube status >/dev/null 2>&1 || minikube start
kubectl create configmap postgres-init --from-file=init.sql=k8s/init.sql --dry-run=client -o yaml | kubectl apply -f -
kubectl create configmap nginx-config --from-file=default.conf=monitoring/nginx.conf --dry-run=client -o yaml | kubectl apply -f -
for f in k8s/*.yaml; do kubectl apply -f "$f"; done
echo "Starting Monitoring stack..."
docker compose -f monitoring/docker-compose.yml up -d
echo "Starting Nginx port-forward..."
nohup kubectl port-forward service/nginx 8080:80 > /dev/null 2>&1 &
echo "All services up! Grafana: :3000 | Prometheus: :9090 | Uptime Kuma: :3001"
