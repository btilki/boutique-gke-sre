# Runbook: Redis / cart down

**Alert policy:** `redis-cart-down`
**Architecture:** [Failure scenarios §10](../architecture.md#10-failure-scenarios)

> Full steps expanded in Phase 7; Game day 03.

## Purpose

Restore cart and checkout when Redis or `cartservice` is unavailable, before availability or checkout SLOs burn further downstream.

## Initial triage

1. `kubectl get pods -n boutique -l app=redis-cart` (or the cart Redis workload name)
2. `kubectl logs -n boutique -l app=cartservice --tail=50`
3. Test add-to-cart on the storefront

## Mitigation

1. Restart the Redis StatefulSet if pod state looks corrupt
2. Scale `cartservice` if HPA is capped
3. Restore from backup if data was lost — [redis-restore.md](redis-restore.md)

## Further reading

- [Game day 03](../sre/game-days/03-redis-cart-down.md)
