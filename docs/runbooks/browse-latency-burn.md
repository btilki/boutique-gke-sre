# Runbook: browse latency burn

**Alert policy:** `browse-latency-burn`
**SLO:** Browse p95 &lt; 500ms (goal 0.95 ≤ 500ms) — [catalog](../sre/slos/catalog.md)

## Purpose

Use this runbook when multi-window burn-rate alerts fire on the frontend request latency SLI (HTTPS load balancer `total_latencies`), and the storefront feels slow without a full availability drop.

## Initial triage

1. Confirm user impact: `curl -o /dev/null -s -w '%{time_total}\n' https://boutique.biroltilki.art`
2. Cloud Console → Monitoring → Services → `boutique-frontend` → SLO `browse-latency`
3. Cloud Monitoring → Metrics Explorer → `loadbalancing.googleapis.com/https/total_latencies` for the boutique frontend url_map
4. `kubectl top pods -n boutique -l app=frontend` and `kubectl get hpa,pdb -n boutique` (if configured)
5. Grafana → golden-signals / SLO overview dashboards (latency design intent) if available
6. Check recent Argo CD sync or digest change: `argocd app get boutique --grpc-web`

## Common causes

- Frontend CPU/memory saturation or single-replica overload
- Slow upstream gRPC calls (productcatalog, cart, currency) inflating page time
- Cold start or image pull after a deploy
- Edge issues: Cloud Armor challenge rate, backend timeout, unhealthy NEG
- url_map / backend service misconfiguration after an ingress change

## Diagnostic tree

```text
Storefront slow?
  ├─ High LB latency, pods healthy → check upstream services + Trace
  ├─ Pods Pending / OOMKilled → capacity / limits / node pool
  ├─ Recent deploy → [bad-deploy-rollback.md](bad-deploy-rollback.md)
  └─ Availability also burning → [browse-availability-burn.md](browse-availability-burn.md)
```

## Escalation

- Fast burn (1 h / 6 h): page on-call; pause non-critical deploys if the budget is falling fast
- Slow burn (24 h): open a ticket; schedule a latency review per [error-budget-policy.md](../sre/error-budget-policy.md)

## Further reading

- [error-budget-policy.md](../sre/error-budget-policy.md)
- [browse-availability-burn.md](browse-availability-burn.md)
- Design intent only — not claimed on the closed path
