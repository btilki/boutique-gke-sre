# Runbook: checkout availability burn

**Alert policy:** `checkout-availability-burn`
**SLO:** Checkout availability 99.95% — [catalog](../sre/slos/catalog.md)

## Purpose

Use this runbook when multi-window burn-rate alerts fire on the checkout availability SLI (successful checkouts divided by attempts), and you need to trace failures along the checkout path.

## Initial triage

1. Cloud Console → Monitoring → Services → `boutique-checkout` → SLO `checkout-availability`
2. Cloud Logging → filter `checkoutservice` for `[PlaceOrder]` errors
3. Cloud Trace → filter `checkoutservice` spans on the checkout path
4. `kubectl get pods -n boutique -l app=checkoutservice`
5. Confirm log-based metrics `boutique/checkout_attempts` and `boutique/checkout_success` still show recent data

## Common causes

- `checkoutservice` pod failures or image pull errors
- Downstream gRPC outage (`paymentservice`, `cartservice`, `shippingservice`)
- Redis cart unavailable
- Log-based metric filter drift after an application log format change

## Escalation

- Fast burn (1 h / 6 h windows): page on-call and consider a checkout-path deploy freeze.
- Slow burn (24 h window): open a ticket and review actions under the error-budget policy.

## Further reading

- [error-budget-policy.md](../sre/error-budget-policy.md)
- [redis-cart-down.md](redis-cart-down.md) if cart state is involved
