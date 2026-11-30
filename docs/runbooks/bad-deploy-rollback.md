# Runbook: bad deploy rollback

**Alert policy:** `bad-deploy-rollback` (deploy failure / error-rate spike)
**Severity:** SEV2–SEV3
**Architecture:** [Deployment flow §7](../architecture.md#7-deployment-flow)

## Purpose

Restore service health after a faulty GitOps deploy, whether the cause is a bad image digest, application config, or Helm values change.

## When to use

- Error-rate SLO burn after an Argo CD sync
- Failed rollout; pods in CrashLoopBackOff after a manifest change
- Game day scenario 01

## Prerequisites

- `kubectl` access to the cluster
- Argo CD UI: `argocd.boutique.biroltilki.art`

## Steps

1. Confirm impact: `curl -I https://boutique.biroltilki.art`; check Argo CD app health
2. Identify the last good commit (digest in `gitops/apps/boutique/values-images.yaml`)
3. Revert the PR or `git revert` the bad merge on `main`
4. **Manual Argo CD sync** the `boutique` Application
5. Verify pods: `kubectl get pods -n boutique`
6. Smoke-test the storefront and checkout flow

## Validation

```bash
curl -I https://boutique.biroltilki.art
kubectl get pods -n boutique
```

## Escalation

SEV2 if checkout is unavailable for more than 15 minutes → [severity.md](../sre/incident-response/severity.md)

## Further reading

- [Game day 01](../sre/game-days/01-bad-deploy-rollback.md)
- [operations](../operations.md)
