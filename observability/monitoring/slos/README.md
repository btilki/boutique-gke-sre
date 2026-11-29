# Cloud Monitoring SLO definitions

Service Level Objective resources for browse and checkout paths.

## Purpose

Define SLIs and targets in Cloud Monitoring aligned with [docs/sre/slos/catalog.md](../../../docs/sre/slos/catalog.md).

## Reference artifacts

| File                         | SLO                          | Status                                                               |
| ---------------------------- | ---------------------------- | -------------------------------------------------------------------- |
| `browse-availability.yaml`   | Browse availability 99.9%    | Applied on closed path (Topic 13; cluster later decommissioned)      |
| `checkout-availability.yaml` | Checkout availability 99.95% | Applied on closed path (Topic 13; cluster later decommissioned)      |
| `browse-latency.yaml`        | Browse p95 &lt; 500ms        | **In the repo only** — design intent; **not claimed** on closed path |
| `checkout-latency.yaml`      | Checkout p95 &lt; 1000ms     | **In the repo only** — design intent; **not claimed** on closed path |

### Latency SLI notes (design intent)

| SLO                | Metric source                                      | Prerequisite                                                                                                           |
| ------------------ | -------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `browse-latency`   | HTTPS LB `https/total_latencies`                   | Ingress + traffic                                                                                                      |
| `checkout-latency` | Log-based DISTRIBUTION `boutique/checkout_latency` | [../log-based-metrics/checkout-latency.yaml](../log-based-metrics/checkout-latency.yaml); Trace/OTel fallback possible |

Burn alerts for latency SLOs (also design intent): `browse-latency-burn`, `checkout-latency-burn` + `scripts/create-latency-burn-rate-policies.sh`.

## Implementation options

- Console / Monitoring API — **availability:** Topic [13](../../../docs/guides/setup/13-observability-slos.md)
- Terraform `google_monitoring_slo` in `terraform/modules/monitoring/` (optional flags; default off)

## Validation

Verify in **GCP Console → Monitoring → Services** (`boutique-frontend`, `boutique-checkout`), or:

```bash
curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  "https://monitoring.googleapis.com/v3/projects/boutique-gke/services/boutique-frontend/serviceLevelObjectives/browse-latency" \
  | python3 -c "import sys,json; s=json.load(sys.stdin); print(s['displayName'], s['goal'])"
```

> Stable `gcloud` has no `monitoring services list` subcommand. Use Console or the Monitoring REST API.
> Repo-only check today: files exist and match [catalog.md](../../../docs/sre/slos/catalog.md) targets.

## Further reading

- [../README.md](../README.md)
- [docs/sre/error-budget-policy.md](../../../docs/sre/error-budget-policy.md)
- [docs/guides/setup/13-observability-slos.md](../../../docs/guides/setup/13-observability-slos.md)
