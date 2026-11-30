# Game day 04 — Alert routing

## Purpose

Provide end-to-end verification that Cloud Monitoring alerts reach PagerDuty with the correct severity context and runbook links.

## When to use

After [guides/setup/14-pagerduty.md](../../guides/setup/14-pagerduty.md) on a rebuild. **Deferred** on the closed path — see [STATUS](reports/STATUS.md).

## Prerequisites

- [oncall/test-alerts.md](../oncall/test-alerts.md)
- Notification channels in GCP project `boutique-gke`
- On-call schedule active in PagerDuty

## Architecture

```
Cloud Monitoring alert → notification channel → PagerDuty service → on-call engineer
```

Each production policy should document a runbook URL that points under `docs/runbooks/`.

## Step-by-step implementation

1. Follow [test-alerts.md](../oncall/test-alerts.md) for a synthetic alert
2. Confirm a PagerDuty incident is created with a runbook link
3. Acknowledge and resolve per the playbook
4. Optionally trigger a brief uptime check failure for `uptime-check-failed`
5. Document latency: fire → page → ack

## Validation

- PagerDuty incident visible on mobile/web
- Runbook URL opens the correct markdown in GitHub/repo browser
- No alert black holes (test + prod channels)

## Troubleshooting

| Symptom         | Cause                | Fix                               |
| --------------- | -------------------- | --------------------------------- |
| No page         | Wrong channel        | Re-link the PagerDuty integration |
| Duplicate pages | Overlapping policies | Deduplicate alert conditions      |

## Common mistakes

- Testing only email, not PagerDuty push
- Missing runbook URL in policy user labels

## Best practices

- Re-test alert routing quarterly because PagerDuty schedules and GCP channels drift over time
- Include the secondary escalation path in the exercise so coverage is not primary-only

## Production considerations

- Label test alerts `severity=test` to avoid SEV1 confusion

## Security considerations

- Keep PagerDuty API keys in Secret Manager only

## Further reading

- [oncall/escalation.md](../oncall/escalation.md)
- [slos/catalog.md](../slos/catalog.md)
- After run: copy [reports/TEMPLATE.md](reports/TEMPLATE.md) → dated report; update [reports/STATUS.md](reports/STATUS.md)
- Status: **Deferred** until cluster rebuild + PagerDuty — [STATUS.md](reports/STATUS.md)
