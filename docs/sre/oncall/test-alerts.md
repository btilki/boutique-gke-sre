# Test alerts

## Purpose

Verify that PagerDuty and Cloud Monitoring notification routing work end to end before you rely on production on-call.

## When to use

- After PagerDuty setup ([guides/setup/14-pagerduty.md](../../guides/setup/14-pagerduty.md))
- Start of a new on-call rotation (optional)
- Game day 04 — alert routing (deferred until rebuild; see [STATUS](../game-days/reports/STATUS.md))

## Prerequisites

- Editor access to Cloud Monitoring in `boutique-gke`
- PagerDuty service linked to a notification channel
- Mobile push enabled for the on-call user

## Architecture

A synthetic alert or uptime check should exercise the same notification channel path that production burn-rate alerts use.

## Step-by-step implementation

1. Cloud Console → Monitoring → Alerting → **Create policy**
2. Add a condition: **Metric threshold** on a test metric OR use **Uptime check** on an internal test path
3. Set the notification channel → PagerDuty boutique service
4. Add user label: `runbook_url=https://github.com/btilki/boutique-gke-sre/blob/main/docs/sre/oncall/test-alerts.md`
5. Set `severity=test` in documentation or the display name
6. Trigger the condition (or use **TEST NOTIFICATION** on the channel if available)
7. Confirm push/SMS/email on the on-call device
8. Acknowledge and resolve in PagerDuty
9. Delete or disable the test policy after success

## Validation

- Incident appears in PagerDuty within 2 minutes of trigger
- Runbook link visible in incident details
- No duplicate pages to non-on-call users

## Troubleshooting

| Symptom          | Cause                 | Fix                                   |
| ---------------- | --------------------- | ------------------------------------- |
| No incident      | Integration key wrong | Re-create the PD notification channel |
| Delay &gt; 5 min | Aggregation window    | Lower alignment period for test only  |

## Common mistakes

- Leaving a test policy enabled with production-like thresholds
- Testing email only, not push

## Best practices

- Name test policies `TEST-*` so they are never confused with production burn alerts
- Record the test date in the on-call handoff log so the next shift knows routing was recently validated

## Production considerations

- Run during business hours first
- After rebuild, coordinate with Game day 04 for a full burn-rate test

## Security considerations

- Store PD integration keys in Secret Manager / Terraform, not in Git

## Further reading

- [oncall/README.md](README.md)
- [game-days/04-alert-routing.md](../game-days/04-alert-routing.md)
