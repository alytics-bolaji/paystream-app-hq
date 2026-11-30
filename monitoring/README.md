# Paystream Monitoring (Week 16)

This folder turns the Paystream API from a black box into something you can
*watch*. The backend now exposes Prometheus metrics; here you install
Prometheus to collect them, Grafana to chart them, and an alert that fires
when transfers get slow.

Everything runs on your local `minikube`. No cloud, no cost.

## What's in here

| File | What it is |
|------|------------|
| `grafana-dashboard.json` | A ready-made Grafana dashboard (5 panels) you import. |
| `grafana-dashboard.annotated.jsonc` | A commented, read-only copy of the dashboard JSON for learning (do NOT import this one). |
| `prometheus-values.yaml` | Helm values that load our alert rules into Prometheus. |
| `alert-rules.yaml` | The same alert rules, standalone and commented, for reading. |
| `README.md` | This guide. |

## How the pieces fit together

```
  Paystream API pod --(/internal/metrics)--> Prometheus --> Grafana (dashboards)
     prometheus.io/scrape annotations            |
                                                  '--> Alert rules (fire when slow)
```

The API pod carries three annotations (already in `k8s/api.yaml` and the Helm
chart) that tell Prometheus to scrape it:

```yaml
prometheus.io/scrape: "true"
prometheus.io/port:   "3000"
prometheus.io/path:   "/internal/metrics"
```

The metric that matters is `http_request_duration_seconds`, a **histogram**
of how long every request took, labelled by `method`, `route` and
`status_code`.

## Prerequisites

* `minikube` running, with the Paystream app deployed and reachable (Week 13).
* `kubectl` pointed at the minikube cluster.
* `helm` installed.

## 1. Add the Helm repositories

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

## 2. Install Prometheus (with our alerts)

```bash
helm install prometheus prometheus-community/prometheus \
  -f monitoring/prometheus-values.yaml
```

Prometheus auto-discovers any pod with the `prometheus.io/scrape` annotation,
so it finds the Paystream API on its own. The values file adds our two alert
rules.

Wait for the pods, then open the Prometheus UI:

```bash
kubectl rollout status deploy/prometheus-server
kubectl port-forward deploy/prometheus-server 9090:9090
```

Visit <http://localhost:9090>. Under **Status -> Targets** you should see the
Paystream API listed as **UP**. Under **Alerts** you should see
`HighTransferLatency` and `HighErrorRate` (both green/inactive for now).

## 3. Install Grafana

```bash
helm install grafana grafana/grafana
```

Get the admin password and open Grafana:

```bash
kubectl get secret grafana -o jsonpath="{.data.admin-password}" | base64 -d ; echo
kubectl port-forward deploy/grafana 3001:3000
```

Visit <http://localhost:3001> and log in as `admin` with that password.

## 4. Add the Prometheus data source

In Grafana: **Connections -> Data sources -> Add data source -> Prometheus**.
Set the URL to the in-cluster Prometheus service:

```
http://prometheus-server
```

Click **Save & test** -- it should say the data source is working.

## 5. Import the dashboard

**Dashboards -> New -> Import -> Upload JSON file**, choose
`monitoring/grafana-dashboard.json`, pick the Prometheus data source you just
added, and **Import**.

You now have the **Paystream - Transfers** dashboard with five panels:

| Panel | What it shows |
|-------|---------------|
| Transfer latency p95 (stat) | The current 95th-percentile POST /transfers time. |
| Transfer p95 over time | The same number as a line, so you see trends. |
| Request rate by route | Requests/sec per endpoint. |
| 5xx error rate | Server errors/sec. |
| Overall p95 latency | p95 across all routes. |

## The PromQL you should understand

p95 latency of money transfers (the headline number):

```promql
histogram_quantile(0.95,
  sum(rate(http_request_duration_seconds_bucket{route="/transfers", method="POST"}[5m]))
  by (le))
```

Request rate per route:

```promql
sum(rate(http_request_duration_seconds_count[5m])) by (route)
```

Server-error rate:

```promql
sum(rate(http_request_duration_seconds_count{status_code=~"5.."}[5m]))
```

`rate(...[5m])` means "per-second average over the last 5 minutes".
`histogram_quantile(0.95, ...)` reads the histogram's `_bucket` series and
estimates the value 95% of requests came in under.

## Making the alert fire (the demo)

The API has a **gated slowdown** for teaching, off by default. Turn it on and
every real request sleeps for the given milliseconds:

```bash
kubectl set env deploy/paystream-api SLOW_MS=800
```

Within a couple of minutes the transfer p95 climbs past 0.5s, the dashboard
panel goes up, and in Prometheus -> Alerts the `HighTransferLatency` alert
turns yellow (**pending**) then red (**firing**). You just watched monitoring
catch a problem before any customer called.

Turn it back off when you're done:

```bash
kubectl set env deploy/paystream-api SLOW_MS-
```

(The trailing `-` removes the variable.) The health, readiness and
`/internal/metrics` paths are never slowed, so the pod stays healthy and
scrapes keep working throughout.

## Cleanup

```bash
helm uninstall grafana
helm uninstall prometheus
```
