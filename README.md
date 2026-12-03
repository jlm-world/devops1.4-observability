 <div align="center">

# Project 4 — Kubernetes & Monitoring

**Container Orchestration · Metrics · Dashboards · Alerting**

A hands-on observability project deploying a Flask Inventory API, PostgreSQL, and Nginx on Minikube, with Prometheus, Grafana, and Uptime Kuma for monitoring and alerts.

[Architecture](#architecture) · [Features](#features) · [Setup](#setup) · [Screenshots](#screenshots) · [Project Structure](#project-structure)

</div>

---

## Architecture

```text
                 MINIKUBE (Kubernetes)
  ┌──────────────────────────────────────────┐
  │                                          │
  │   Flask Inventory API ───── PostgreSQL   │
  │      │                   (PostgreSQL 16) │
  │      │                                   │
  │      ├── Readiness / Liveness Probes     │
  │      └── HPA (1–3 replicas)              │
  │                                          │
  │   Nginx ─── /nginx_status                │
  │                                          │
  └──────────────────┬───────────────────────┘
                     │
             Port-forward :8080
                     │
             Nginx Exporter :9113
                     │
  ┌──────────────────▼───────────────────────┐
  │          MONITORING (Docker Compose)     │
  │                                          │
  │  Node Exporter :9100 ─────┐              │
  │  cAdvisor :8082 ──────────┤              │
  │  Nginx Exporter :9113 ────┤              │
  │                           ▼              │
  │                     Prometheus :9090     │
  │                           │              │
  │                     Grafana :3000        │
  │                                          │
  │  Uptime Kuma :3001 ── API Health Checks  │
  │                          │               │
  │                     Webhook Alerts       │
  └──────────────────────────────────────────┘
```

## Features

| Component | Implementation |
|---|---|
| Orchestration | Minikube / Kubernetes |
| Application | Flask Inventory API |
| Database | PostgreSQL 16 with `init.sql` |
| Web server | Nginx with `stub_status` |
| Health checks | Kubernetes readiness and liveness probes |
| Autoscaling | HPA, 1–3 replicas, 50% CPU target |
| Metrics | Prometheus, Node Exporter, cAdvisor |
| Nginx metrics | Nginx Prometheus Exporter |
| Dashboards | Grafana |
| Availability & alerts | Uptime Kuma with webhook notifications |

## Monitoring Workflow

- **Prometheus:** Scrapes itself and the Node Exporter, cAdvisor, and Nginx Exporter.
- **Grafana:** Visualizes collected metrics through dashboards.
- **Uptime Kuma:** Checks the Inventory API endpoint and sends webhook notifications when availability changes.
- **Nginx Exporter:** Converts Nginx `stub_status` information into Prometheus metrics.

## Setup

Clone the repository and start the environment:

```bash
git clone https://github.com/jlm-world/devops1.4-observability.git
cd devops1.4-observability

chmod +x start.sh
./start.sh
```

The startup script starts Minikube, applies Kubernetes manifests and ConfigMaps, launches the Docker Compose monitoring stack, and starts the Nginx port-forward.

### Access Services

| Service | Local URL |
|---|---|
| Grafana | http://localhost:3000 |
| Prometheus | http://localhost:9090 |
| Uptime Kuma | http://localhost:3001 |
| cAdvisor | http://localhost:8082 |
| Node Exporter | http://localhost:9100 |
| Nginx Exporter | http://localhost:9113 |

The API is exposed through its Kubernetes NodePort service. Uptime Kuma uses a separate API port-forward for its health checks.

## Screenshots

**Kubernetes Pods and HPA**

![Kubernetes Pods and HPA](screenshots/pods.png)

**Grafana Monitoring Dashboard**

![Grafana Dashboard](screenshots/grafana.png)

**Prometheus Targets**

![Prometheus Targets](screenshots/targets.png)

**Uptime Kuma Monitoring**

![Uptime Kuma](screenshots/kuma.png)

## Project Structure

```text
devops1.4-observability/
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── postgres.yaml
│   ├── postgres-service.yaml
│   ├── nginx-deployment.yaml
│   ├── nginx-service.yaml
│   ├── hpa.yaml
│   └── init.sql
├── monitoring/
│   ├── docker-compose.yml
│   ├── prometheus.yml
│   └── nginx.conf
├── screenshots/
│   ├── grafana.png
│   ├── targets.png
│   ├── pods.png
│   └── kuma.png
├── start.sh
└── README.md
```

## Challenges & Solutions

- **Nginx metrics integration:** Added the Nginx Prometheus Exporter to expose metrics from the plain-text `stub_status` endpoint.
- **Cross-environment connectivity:** Used port-forwarding and `host.docker.internal` to connect the Kubernetes-hosted Nginx service with the monitoring containers.
- **Kubernetes configuration:** Used ConfigMaps for PostgreSQL initialization SQL and Nginx configuration.
- **Autoscaling:** Configured CPU and memory resource requests and limits to support HPA operation.
- **Alert verification:** Simulated an API outage and confirmed that Uptime Kuma detected the failure and delivered a webhook notification.

---

<div align="center">

**Project 4 — DevOps Portfolio**

*Kubernetes · Prometheus · Grafana · Uptime Kuma*

</div>