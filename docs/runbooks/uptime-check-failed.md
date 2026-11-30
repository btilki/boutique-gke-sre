# Runbook: uptime check failed

**Alert policy:** `uptime-check-failed`
**Targets** (when DNS is active):

- Storefront: `boutique.biroltilki.art`
- Argo CD: `argocd.boutique.biroltilki.art/healthz`

**Lab note:** After teardown both hostnames are **inactive** ([architecture.md](../architecture.md)) — empty `dig` / failed curls are expected offline; do not treat that as a live SEV.

## Purpose

An external probe cannot reach a public HTTPS edge. That may mean storefront outage (SEV1 candidate), GitOps UI or API health failure (SEV2–SEV3 depending on blast radius), or both.

Read the alert body first (host or check display name) so you do not assume total storefront loss when only one target failed.

## Initial triage

```bash
# Identify which edge failed (alert body / Monitoring incident)
dig +short boutique.biroltilki.art
dig +short argocd.boutique.biroltilki.art

curl -I https://boutique.biroltilki.art
curl -I https://argocd.boutique.biroltilki.art/healthz

kubectl get ingress -n boutique
kubectl get ingress -n argocd
kubectl get pods -n boutique -l app=frontend
kubectl get pods -n argocd
```

## Branch: storefront (`boutique-storefront`)

### Common causes

- DNS delegation or A record drift (`boutique-ingress-ip`)
- TLS certificate not provisioned
- Load balancer / Ingress deleted or misconfigured
- All frontend pods down

### Escalation

SEV1 if confirmed user-facing storefront outage → [severity.md](../sre/incident-response/severity.md)

## Branch: Argo CD (`argocd-ui`)

### Common causes

- DNS / TLS / Ingress on `argocd-ingress-ip`
- Argo CD server pods not Ready
- Cloud Armor / IAP blocking synthetic probes (allow the health path or probe ranges)
- Certificate or backend service misconfiguration after topic 09 / 15

### Escalation

- SEV2 if deploys are blocked and there is no kubectl/GitOps fallback
- SEV3 if the UI is down but `kubectl` / `argocd` CLI still works via API server access

See [operations.md](../operations.md) and [guides/setup/09-argocd-bootstrap.md](../guides/setup/09-argocd-bootstrap.md).

## Further reading

- [uptime-checks/README.md](../../observability/monitoring/uptime-checks/README.md)
- [create-uptime-check.sh](../../scripts/create-uptime-check.sh) / [create-argocd-uptime-check.sh](../../scripts/create-argocd-uptime-check.sh)
- [operations](../operations.md)
