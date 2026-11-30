# On-call escalation

## Purpose

Define when and how to escalate beyond the primary on-call engineer so SEV1–SEV2 incidents get the right people without delay.

## When to use

- SEV1/SEV2 incidents
- Primary unavailable or stuck for more than 15 minutes
- Security or data-integrity concerns

## Prerequisites

- PagerDuty escalation policy configured
- [severity.md](../incident-response/severity.md) understood

## Escalation matrix

| Severity | Condition                                  | Escalate to                         | Target time          |
| -------- | ------------------------------------------ | ----------------------------------- | -------------------- |
| SEV1     | Checkout down or data loss risk            | Secondary + platform lead           | Immediate            |
| SEV2     | Browse degraded &gt; 15 min                | Secondary on-call                   | 15 min               |
| SEV3     | Single service degraded, workaround exists | Primary continues; notify secondary | 30 min if unresolved |
| SEV4     | Low impact / internal                      | No page escalation                  | —                    |

## Steps

1. Primary acknowledges and attempts runbook mitigation
2. If no improvement in the matrix window → **escalate** in PagerDuty (next level)
3. Platform lead joins the bridge for SEV1; comms owner assigned
4. Document decision points in the incident timeline
5. After resolution, schedule a postmortem for SEV1–SEV2

## Validation

- Escalation policy test in PagerDuty shows the correct order
- After rebuild: secondary receives a page during Game day 04 (deferred on the closed path)

## Troubleshooting

| Symptom            | Cause           | Fix                    |
| ------------------ | --------------- | ---------------------- |
| Escalation loop    | Circular policy | Fix PagerDuty schedule |
| Wrong person paged | Outdated roster | Update PD schedule     |

## Common mistakes

- Waiting too long on a SEV1 checkout outage
- Escalating without a summary for the next responder

## Best practices

- On escalation, hand off impact, actions already taken, and the current hypothesis so the next responder can continue without rework
- Use [comms.md](../incident-response/comms.md) templates when stakeholders need a written status

## Production considerations

- Open a GCP support case for regional GKE control plane issues (SEV1)

## Security considerations

- Involve security for suspected compromise before destructive recovery

## Further reading

- [playbook.md](playbook.md)
- [game-days/04-alert-routing.md](../game-days/04-alert-routing.md)
