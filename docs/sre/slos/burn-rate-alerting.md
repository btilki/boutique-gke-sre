# Multi-window burn-rate alerting

## Purpose

Describe how Cloud Monitoring alert policies detect SLO error-budget burn, using Google SRE multi-window, multi-burn-rate rules so fast and slow degradations both reach on-call at the right urgency.

## When to use

- Implementing SLO alerts in Phase 6 ([guides/setup/13-observability-slos.md](../../guides/setup/13-observability-slos.md))
- Tuning alert noise after false positives
- On-call training; Game day 04 after rebuild (deferred on the closed path)

## Prerequisites

- SLOs created in Cloud Monitoring ([catalog.md](catalog.md))
- Notification channel to PagerDuty configured
- Runbooks published under `docs/runbooks/`

## Architecture

Burn-rate alerting compares short-window SLI consumption against the budget implied by the SLO target. Fast burns trigger a page while there is still time to act; slow burns open a ticket before the monthly budget is silently exhausted.

```
SLI time series (Cloud Monitoring)
  → Alert policy (multi-window burn condition)
  → Notification channel (PagerDuty + runbook URL)
  → On-call acknowledges → runbook
```

## Burn-rate windows

| Window | Burn rate multiplier | Typical response   |
| ------ | -------------------- | ------------------ |
| 1h     | 14.4×                | Page — fast burn   |
| 6h     | 6×                   | Page               |
| 1d     | 3×                   | Ticket             |
| 3d     | 1×                   | Ticket — slow burn |

> **Cloud Monitoring API:** Maximum burn-rate lookback is **24 h**. Use a second **24 h / 1×** condition as the slow-burn ticket window when creating policies via API or `scripts/create-burn-rate-policies.sh`.

**Why multi-window:** A single long window misses fast outages; a single short window pages on brief blips. Combining windows cuts false positives while still catching real incidents ([Google SRE workbook](https://sre.google/workbook/alerting-on-slos/)).

## Alert policy → runbook mapping

| Alert policy name            | Runbook                                                                       |
| ---------------------------- | ----------------------------------------------------------------------------- |
| `browse-availability-burn`   | [browse-availability-burn.md](../../runbooks/browse-availability-burn.md)     |
| `checkout-availability-burn` | [checkout-availability-burn.md](../../runbooks/checkout-availability-burn.md) |
| `browse-latency-burn`        | [browse-latency-burn.md](../../runbooks/browse-latency-burn.md)               |
| `checkout-latency-burn`      | [checkout-latency-burn.md](../../runbooks/checkout-latency-burn.md)           |
| `uptime-check-failed`        | [uptime-check-failed.md](../../runbooks/uptime-check-failed.md)               |

Every policy **must** include a runbook URL in documentation or notification metadata, for example:

```
https://github.com/<org>/boutique-gke-sre/blob/main/docs/runbooks/browse-availability-burn.md
```

## Step-by-step implementation

1. Create availability SLOs (topic 13), then latency SLOs (latency design intent)
2. Create alert policies using **SLO burn rate** conditions
3. Add burn-rate thresholds for 1h and 6h (page), 1d and 3d (ticket) — API max lookback 24h
4. Attach the PagerDuty notification channel
5. Add the runbook URL to policy documentation (registry: `observability/monitoring/runbooks.yaml`)
6. Create latency burn policies via `./scripts/create-latency-burn-rate-policies.sh`
7. Test via [test-alerts.md](../oncall/test-alerts.md) or Game day 04 (deferred until rebuild)

## Validation

- Trigger a synthetic burn or use a test policy
- PagerDuty incident within 2 minutes
- Runbook link visible in the incident

## Troubleshooting

| Symptom         | Cause                    | Fix                                    |
| --------------- | ------------------------ | -------------------------------------- |
| No pages        | Threshold too high       | Lower burn multiplier on the 1h window |
| Alert storm     | Missing multi-window AND | Require both short and long windows    |
| Missing runbook | Label not set            | Add `runbook_url` user label           |

## Common mistakes

- Alerting on a raw metric without an SLO object
- Same threshold for browse and checkout (different budgets)

## Best practices

- Start with the SRE workbook default multipliers and windows, then tune noise only after you have game-day or production evidence
- When you change thresholds, document the rationale in a postmortem or change record so on-call understands the new behavior

## Production considerations

- Alert fatigue → on-call ignores pages; review monthly
- Error budget policy may freeze deploys while burns are active ([error-budget-policy.md](../error-budget-policy.md))

## Security considerations

- Keep PagerDuty keys in Secret Manager / Terraform, not in Git

## Further reading

- [catalog.md](catalog.md)
- [Cloud Monitoring SLO alerts](https://cloud.google.com/stackdriver/docs/solutions/slo-monitoring#alerting_on_slo)
- [game-days/04-alert-routing.md](../game-days/04-alert-routing.md)
