# On-call playbook

## Purpose

Provide a step-by-step flow when a PagerDuty page fires for boutique-gke-sre, from acknowledge through resolve and follow-up.

## When to use

- Any production alert during an on-call shift
- Training for new on-call engineers

## Prerequisites

- [oncall/README.md](README.md) shift checklist complete
- Runbook URL from the alert payload or [runbooks/README.md](../../runbooks/README.md)

## Architecture

Each page should follow a simple chain: alert, acknowledge, triage, mitigate, communicate if needed, resolve, and document follow-up.

## Step-by-step implementation

1. **Acknowledge** the PagerDuty incident within 5 minutes
2. **Assess severity** using [severity.md](../incident-response/severity.md)
3. **Open the runbook** linked from the alert (e.g. `browse-availability-burn`)
4. **Triage user impact:** `curl -I https://boutique.biroltilki.art`; test checkout
5. **Check recent changes:** Argo CD sync history, last merged PR
6. **Mitigate** per runbook (rollback, scale, restore Redis, etc.)
7. **Communicate** per [comms.md](../incident-response/comms.md) if SEV2+
8. **Resolve** when the SLO has recovered; note the timeline in PagerDuty
9. **Follow-up:** postmortem template for SEV1–SEV2

## Validation

- Storefront and checkout paths healthy
- Alert auto-resolves or is manually resolved with a reason
- No ongoing burn on the primary SLO

## Troubleshooting

| Symptom          | Cause               | Fix                                               |
| ---------------- | ------------------- | ------------------------------------------------- |
| Flapping alert   | Threshold too tight | Tune after the incident; temporary mute with care |
| Runbook mismatch | Renamed policy      | Update Cloud Monitoring user labels               |

## Common mistakes

- Deep debugging before assessing user impact
- Closing the incident before metrics are green

## Best practices

- For SEV1, designate one incident commander so decisions stay coherent under pressure
- Capture `kubectl get events` early before pods are replaced and evidence disappears

## Production considerations

- Prefer Git revert over in-cluster patches
- Document manual Argo CD sync in the incident log

## Security considerations

- Do not paste secrets in PagerDuty notes

## Further reading

- [escalation.md](escalation.md)
- [test-alerts.md](test-alerts.md)
