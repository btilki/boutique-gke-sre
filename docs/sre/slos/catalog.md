# SLO catalog — boutique-gke-sre

## Purpose

Define SLIs, SLO targets, and alert linkages for Online Boutique on `boutique.biroltilki.art`, so the team can measure user-facing reliability and tie burns to runbooks.

## When to use

- Implementing Cloud Monitoring SLOs (Phase 6)
- Incident triage (“are we burning budget?”)
- Game days and error-budget exercises

## Prerequisites

- Workloads running with metrics in Cloud Monitoring or Managed Prometheus
- [architecture.md](../../architecture.md) §13

## Architecture

SLOs are implemented in **Cloud Monitoring** from load-balancer, custom, or log-based metrics. When burn-rate policies fire, notifications go to PagerDuty with runbook URLs attached. **Grafana** supports triage dashboards, and **Cloud Trace** helps debug checkout latency when latency SLIs are in scope.

## Service objectives

The availability SLOs below were implemented on the closed reference path (topic 13). Latency SLOs are **not** claimed on the closed path; they remain design intent only.

### Browse (frontend)

| SLI          | Definition                                             | Target         | Window         | Path                   |
| ------------ | ------------------------------------------------------ | -------------- | -------------- | ---------------------- |
| Availability | Successful HTTP responses / total requests to frontend | **99.9%**      | 30-day rolling | Closed path (topic 13) |
| Latency      | p95 request duration (frontend)                        | **&lt; 500ms** | 30-day rolling | Design intent only     |

**User journey:** Home, product browse, cart view (pre-checkout).

**SLI sources (indicative):**

- Availability: HTTPS LB request count + 5xx ratio, or a custom metric from frontend
- Latency: LB backend latency p95 or a log-based metric from structured access logs (apply via latency design intent)

### Checkout

| SLI          | Definition                                 | Target          | Window         | Path                   |
| ------------ | ------------------------------------------ | --------------- | -------------- | ---------------------- |
| Availability | Successful checkout completions / attempts | **99.95%**      | 30-day rolling | Closed path (topic 13) |
| Latency      | p95 checkout path duration                 | **&lt; 1000ms** | 30-day rolling | Design intent only     |

**User journey:** Place order via `checkoutservice`.

**SLI sources (indicative):**

- Availability: gRPC/HTTP success rate on `checkoutservice` (OTel or log-based metric)
- Latency: Cloud Trace span p95 for the checkout path (frontend → checkout → payment) (apply via latency design intent)

## Error budget

| Target            | Monthly error budget (approx.) |
| ----------------- | ------------------------------ |
| 99.9% (browse)    | ~43.2 minutes downtime         |
| 99.95% (checkout) | ~21.6 minutes downtime         |

Policy: [error-budget-policy.md](../error-budget-policy.md)

## Burn-rate alerting

Multi-window burn rates per [burn-rate-alerting.md](burn-rate-alerting.md):

| Window | Multiplier | Response           |
| ------ | ---------- | ------------------ |
| 1h     | 14.4×      | Page               |
| 6h     | 6×         | Page               |
| 1d     | 3×         | Ticket             |
| 3d     | 1×         | Ticket (slow burn) |

## Alert → runbook mapping

| Alert policy                 | Runbook                                                                       | Path               |
| ---------------------------- | ----------------------------------------------------------------------------- | ------------------ |
| `browse-availability-burn`   | [browse-availability-burn.md](../../runbooks/browse-availability-burn.md)     | Closed path        |
| `checkout-availability-burn` | [checkout-availability-burn.md](../../runbooks/checkout-availability-burn.md) | Closed path        |
| `browse-latency-burn`        | [browse-latency-burn.md](../../runbooks/browse-latency-burn.md)               | Design intent only |
| `checkout-latency-burn`      | [checkout-latency-burn.md](../../runbooks/checkout-latency-burn.md)           | Design intent only |
| `uptime-check-failed`        | [uptime-check-failed.md](../../runbooks/uptime-check-failed.md)               | Closed path        |
| `bad-deploy-rollback`        | [bad-deploy-rollback.md](../../runbooks/bad-deploy-rollback.md)               | Closed path        |
| `redis-cart-down`            | [redis-cart-down.md](../../runbooks/redis-cart-down.md)                       | Closed path        |

## Observability ownership

| Signal        | Owner    | Backend                       | Consumer                               |
| ------------- | -------- | ----------------------------- | -------------------------------------- |
| SLOs / SLIs   | SRE      | Cloud Monitoring              | Error budgets, burn alerts → PagerDuty |
| Dashboards    | Platform | Grafana                       | On-call, game days                     |
| Metrics (app) | Platform | Managed Prometheus            | SLO queries, HPA (optional)            |
| Traces        | Platform | Cloud Trace                   | Checkout latency debugging             |
| Logs          | Platform | Cloud Logging                 | Log-based metrics, triage              |
| Errors        | App/SRE  | Error Reporting               | Exception aggregation                  |
| Uptime        | SRE      | Cloud Monitoring uptime check | External probe on storefront URL       |

## Step-by-step implementation

- Availability SLOs + burn alerts: [guides/setup/13-observability-slos.md](../../guides/setup/13-observability-slos.md)
- Latency SLOs: design intent only under `observability/monitoring/slos/` (not claimed on the closed path)

## Validation

**After rebuild only** (hostnames are offline until then — [architecture.md](../../architecture.md)):

```bash
gcloud monitoring slos list --project=boutique-gke
curl -I https://boutique.biroltilki.art
```

SLO dashboards show data after traffic; burn alerts are tested via [test-alerts.md](../oncall/test-alerts.md).

## Troubleshooting

| Symptom          | Cause                    | Fix                                            |
| ---------------- | ------------------------ | ---------------------------------------------- |
| SLO no data      | Missing metrics          | Verify OTel / LB metrics                       |
| False burn pages | Threshold too aggressive | [burn-rate-alerting.md](burn-rate-alerting.md) |

## Common mistakes

- SLO on a lagging indicator only (no user-facing SLI)
- Missing runbook URL on the alert policy

## Best practices

- Start with browse and checkout user journeys, then add per-service SLOs only when you have a clear consumer need
- Review SLO compliance monthly so drift in targets or SLI sources is caught early

## Production considerations

- High-cardinality labels inflate monitoring cost, so avoid per-pod SLO labels unless you have a strong operational reason

## Security considerations

- SLO data is operational metadata; keep PII out of log-based SLI filters

## Further reading

- [burn-rate-alerting.md](burn-rate-alerting.md)
- [guides/setup/13-observability-slos.md](../../guides/setup/13-observability-slos.md)
- [Google SRE SLO chapter](https://sre.google/sre-book/service-level-objectives/)
