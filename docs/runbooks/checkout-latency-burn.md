# Runbook: checkout latency burn

**Alert policy:** `checkout-latency-burn`
**SLO:** Checkout p95 &lt; 1000ms (goal 0.95 ≤ 1s) — [catalog](../sre/slos/catalog.md)

## Purpose

Use this runbook when multi-window burn-rate alerts fire on the checkout path latency SLI (`boutique/checkout_latency` distribution, or Trace/OTel fallback), and checkout completes but exceeds the latency budget.

## Initial triage

1. Cloud Console → Monitoring → Services → `boutique-checkout` → SLO `checkout-latency`
2. Cloud Trace → filter `checkoutservice` / `PlaceOrder` — identify slow spans (payment, cart, shipping, email)
3. Cloud Logging → `checkoutservice` for slow or retried `[PlaceOrder]` paths
4. Confirm log-based metric `boutique/checkout_latency` has recent distribution data (latency design intent)
5. `kubectl get pods -n boutique -l 'app in (checkoutservice,paymentservice,cartservice,shippingservice,redis-cart)'`
6. If cart is involved: [redis-cart-down.md](redis-cart-down.md)

## Common causes

- Downstream gRPC latency (`paymentservice`, `cartservice` / Redis, `shippingservice`)
- Redis cart saturation or failover
- Checkout pod resource pressure or a single replica
- Log-based metric extraction drift (missing latency field → empty SLO series / false burn)
- Recent digest deploy that introduced a slower dependency path

## Diagnostic tree

```text
Checkout slow?
  ├─ Trace shows payment/cart span dominant → fix that dependency
  ├─ Redis errors / restarts → [redis-cart-down.md](redis-cart-down.md)
  ├─ Availability also burning → [checkout-availability-burn.md](checkout-availability-burn.md)
  ├─ Metric has no data → fix checkout_latency extractor or use Trace fallback (latency design intent)
  └─ Recent deploy → [bad-deploy-rollback.md](bad-deploy-rollback.md)
```

## Escalation

- Fast burn (1 h / 6 h): page on-call; consider a checkout feature freeze if the budget is near exhaustion
- Slow burn (24 h): open a ticket; run an error-budget review

## Further reading

- [error-budget-policy.md](../sre/error-budget-policy.md)
- [checkout-availability-burn.md](checkout-availability-burn.md)
- [redis-cart-down.md](redis-cart-down.md)
- Design intent only — not claimed on the closed path
