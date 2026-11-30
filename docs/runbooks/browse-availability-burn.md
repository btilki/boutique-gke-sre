# Runbook: browse availability burn

**Alert policy:** `browse-availability-burn`
**SLO:** Browse 99.9% availability — [catalog](../sre/slos/catalog.md)

## Purpose

Use this runbook when multi-window burn-rate alerts fire on the frontend availability SLI, so you can confirm storefront impact and narrow the failure quickly.

## Initial triage

1. Check uptime: `curl -I https://boutique.biroltilki.art`
2. Cloud Console → Monitoring → SLOs → browse availability
3. `kubectl get pods -n boutique -l app=frontend`
4. Check Ingress and Cloud Armor backend health — see [guides/setup/15-cloud-armor.md](../guides/setup/15-cloud-armor.md) Validation

## Common causes

- Frontend pod failures or image pull errors
- Ingress, TLS, or static IP misconfiguration
- Upstream dependency outage

## Further reading

- [error-budget-policy.md](../sre/error-budget-policy.md)
