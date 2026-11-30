# Game day 01 — Bad deploy rollback

## Purpose

Exercise detection and rollback when a faulty GitOps deploy degrades `boutique.biroltilki.art`, including the manual Argo CD sync step on the reference path.

## When to use

Scheduled game day; pairs with runbook [bad-deploy-rollback.md](../../runbooks/bad-deploy-rollback.md).

## Prerequisites

- Argo CD: `argocd.boutique.biroltilki.art`
- Ability to merge/revert a PR on `main`
- PagerDuty routing configured

## Architecture

Fault injection introduces a benign misconfiguration (for example a bad environment variable) through a PR, merge, and manual sync. The team then observes burn or error rate and reverts through Git and sync.

## Step-by-step implementation

1. Record baseline: `curl -I https://boutique.biroltilki.art`
2. Open a PR with an intentional non-fatal misconfig (documented in the game-day log)
3. Merge; **manual Argo CD sync** the `boutique` Application
4. Confirm alert `bad-deploy-rollback` or an error-rate spike
5. On-call executes the runbook: revert commit, sync, smoke test
6. Record time-to-detect and time-to-recover

## Validation

```bash
curl -I https://boutique.biroltilki.art
kubectl get pods -n boutique
argocd app get boutique
```

## Troubleshooting

| Symptom             | Cause              | Fix                                            |
| ------------------- | ------------------ | ---------------------------------------------- |
| No alert            | Threshold too high | Tune policy; see Game day 04                   |
| Sync won't rollback | Kyverno deny       | Fix the manifest per the troubleshooting guide |

## Common mistakes

- Injecting a fatal image digest (use a config-only fault)
- Skipping the manual sync step

## Best practices

- Pre-approve the fault PR in the game-day doc so inject scope is explicit before merge
- Ask secondary on-call to observe timing and comms while primary runs the runbook

## Production considerations

- Run in an agreed window; comms per [incident-response/comms.md](../incident-response/comms.md)

## Security considerations

- No real secrets in the fault PR

## Further reading

- [operations](../../operations.md)
- [ADR-003](../../adr/003-manual-argocd-sync.md)
- After run: copy [reports/TEMPLATE.md](reports/TEMPLATE.md) → dated report; update [reports/STATUS.md](reports/STATUS.md)
- Status: **Deferred** until cluster rebuild — [STATUS.md](reports/STATUS.md)
