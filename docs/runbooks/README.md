# Runbooks

This directory aims for one runbook per Cloud Monitoring alert policy. Every alert notification should include the matching runbook URL so on-call can jump straight to response steps.

Registry: [`observability/monitoring/runbooks.yaml`](../../observability/monitoring/runbooks.yaml). Day-2 overview: [operations](../operations.md).

## Closed-path (lived Topics 13–16)

| Runbook                                                        | Alert policy                 |
| -------------------------------------------------------------- | ---------------------------- |
| [browse-availability-burn.md](browse-availability-burn.md)     | Browse availability burn     |
| [checkout-availability-burn.md](checkout-availability-burn.md) | Checkout availability burn   |
| [uptime-check-failed.md](uptime-check-failed.md)               | External uptime check        |
| [bad-deploy-rollback.md](bad-deploy-rollback.md)               | Deploy failure / error spike |
| [redis-cart-down.md](redis-cart-down.md)                       | Cart/checkout degradation    |

## DR / lifecycle

| Runbook                                  | Use                        |
| ---------------------------------------- | -------------------------- |
| [redis-restore.md](redis-restore.md)     | Redis / cart restore notes |
| [cluster-rebuild.md](cluster-rebuild.md) | Rebuild pointer            |
| [teardown.md](teardown.md)               | Ordered destroy            |

## Design intent only (not claimed on closed path)

Latency burn YAML and helper scripts live under `observability/` and `scripts/`. The runbooks below document that design intent; they are **not** part of the Topics 01–16 closed-path proof.

| Runbook                                              | Alert policy          |
| ---------------------------------------------------- | --------------------- |
| [browse-latency-burn.md](browse-latency-burn.md)     | Browse latency burn   |
| [checkout-latency-burn.md](checkout-latency-burn.md) | Checkout latency burn |

Game day status: [sre/game-days/reports/STATUS.md](../sre/game-days/reports/STATUS.md).
