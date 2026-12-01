# Project 4 - Kubernetes & Monitoring

I deployed my Inventory API (Flask + PostgreSQL) and Nginx on Minikube, then added Prometheus, Grafana, and Uptime Kuma to monitor everything and send alerts.

## Architecture

```text
+--------------------------- Minikube ---------------------------+
|  [Flask API (Probes + HPA)] ----> [PostgreSQL 16 (init.sql)]   |
|  [Nginx (/nginx_status)]                                       |
+-------------+--------------------------------------------------+
              |
              v (port-forward :8080)
[Nginx Exporter :9113] --+
[Node Exporter  :9100] --+--> [Prometheus :9090] --> [Grafana :3000]
[cAdvisor       :8082] --+                                 |
                                                           v
[Uptime Kuma    :3001] ----------------------------> [Webhook Alerts]
```

## What's Inside

- Minikube: Flask API, PostgreSQL 16 (with `init.sql`), and Nginx
- Health & Scaling: Liveness/readiness probes and HPA (scales 1 to 3 pods on CPU)
- Monitoring: Prometheus collecting metrics from Node Exporter, cAdvisor, and Nginx Exporter
- Dashboards & Alerts: Grafana dashboard + alert rule, and Uptime Kuma sending webhook alerts

## How to Run

```bash
./start.sh
```

This starts Minikube, applies the files in `k8s/`, runs the monitoring containers, and forwards Nginx on port 8080.

## Screenshots

Pods and HPA:
![Pods and HPA](screenshots/pods.png)

Grafana dashboard:
![Grafana Dashboard](screenshots/grafana.png)

Prometheus targets:
![Prometheus Targets](screenshots/targets.png)

Uptime Kuma:
![Uptime Kuma](screenshots/kuma.png)

## Folder Structure

```text
devops1.4-observability/
├── k8s/
├── monitoring/
├── screenshots/
├── start.sh
└── README.md
```

## What I Fixed

- Prometheus couldn't read Nginx's plain text status page, so I added `nginx-prometheus-exporter` and used `kubectl port-forward`.
- Used Kubernetes ConfigMaps for `init.sql` and `nginx.conf` instead of hardcoding them.
- Added CPU/memory limits in `deployment.yaml` so `metrics-server` and HPA could work.
