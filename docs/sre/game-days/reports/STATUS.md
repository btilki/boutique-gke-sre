# Game day execution status

This table is the honest status of boutique-gke-sre failure exercises. Do **not** mark a scenario executed unless a dated report exists under this directory.

| #   | Scenario            | Guide                              | Status                                        | Report                                           | Notes                                                                                                                                       |
| --- | ------------------- | ---------------------------------- | --------------------------------------------- | ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| 01  | Bad deploy rollback | [01](../01-bad-deploy-rollback.md) | **Deferred** — needs live cluster             | —                                                | Fill [TEMPLATE.md](TEMPLATE.md) after run                                                                                                   |
| 02  | Zone / pod failure  | [02](../02-zone-pod-failure.md)    | **Deferred** — needs live cluster             | —                                                | Requires multi-replica / PDB credibility (GitOps HA)                                                                                        |
| 03  | Redis / cart down   | [03](../03-redis-cart-down.md)     | **Executed**                                  | [Redis cart down](2026-07-04-redis-cart-down.md) | PagerDuty and alert path not verified; Binary Authorization blocked restore — [postmortem](../../postmortems/2026-07-04-redis-cart-down.md) |
| 04  | Alert routing       | [04](../04-alert-routing.md)       | **Deferred** — needs live cluster + PagerDuty | —                                                | Use [test-alerts.md](../../oncall/test-alerts.md)                                                                                           |

## Status definitions

| Status       | Meaning                                                                    |
| ------------ | -------------------------------------------------------------------------- |
| **Executed** | Live inject (or approved tabletop) with a dated report committed           |
| **Deferred** | Guide exists; run blocked until a live rebuild                             |
| **Partial**  | Run happened but success criteria incomplete (document gaps in the report) |

Scenario 03 is **Executed** with known gaps (PagerDuty not exercised). A re-run after rebuild may move gaps to a new report row.

## After each run

1. Copy [TEMPLATE.md](TEMPLATE.md) → `YYYY-MM-DD-<slug>.md`
2. Add a row to [README.md](README.md)
3. Update this STATUS table
4. If gaps warrant: open a postmortem from [postmortems/TEMPLATE.md](../../postmortems/TEMPLATE.md) (example: [Redis cart down](../../postmortems/2026-07-04-redis-cart-down.md))

## Related

- [Game days index](../README.md)
- [operations.md](../../../operations.md) — day-2 SRE narrative
- [implementation-plan.md](../../../guides/implementation-plan.md) — phase map (01–16)
