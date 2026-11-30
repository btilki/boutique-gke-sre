# Deployment

This page explains how images reach the cluster in this repository: CI updates digests in Git, and Argo CD syncs the cluster. GitHub Actions does **not** call `kubectl` or `argocd sync`.

Supply-chain gates sit before a digest lands in Git (Trivy + cosign). Binary Authorization and Kyverno sit at admit time. Reliability after deploy is covered in [operations](../operations.md).

More detail: [architecture](../architecture.md) · [security](../security.md). Full rebuild: [setup 01–16](setup/README.md). Phase map: [implementation plan](implementation-plan.md).

## Paths to the cluster

| Step                 | How it works                                                               |
| -------------------- | -------------------------------------------------------------------------- |
| Mirror / scan / sign | `build-scan-sign.yml` → Artifact Registry + cosign (Topics 07–08 · 12)     |
| Digest PR            | `manifest-digest-pr.yml` updates `gitops/apps/boutique/values-images.yaml` |
| Apply                | **Manual** Argo CD Sync ([ADR-003](../adr/003-manual-argocd-sync.md))      |
| Smoke                | Topic [16](setup/16-smoke-validation.md)                                   |

The Makefile does **not** deploy workloads. Use [`make lint` / `make docs-check`](../../Makefile) for local checks only.

## Promotion model

1. Run the supply-chain workflow so signed digests exist in Artifact Registry.
2. Merge the digest PR into `main`.
3. Sync the `boutique` Application in Argo CD by hand.
4. Confirm pods and HTTPS; watch SLOs and burn alerts.

Hard rules: use digest-only images, keep **CI from deploying**, and do not retag `:latest`.

## Rollback

Desired state lives in Git. Prefer `git revert` of the digest commit, then Sync Argo if the app is on manual sync.

| Anti-pattern                  | Why                                         |
| ----------------------------- | ------------------------------------------- |
| `kubectl set image` only      | The next Argo sync puts the bad digest back |
| Hot-patch digests outside Git | Breaks the CI and GitOps contract           |

Procedure: [bad-deploy-rollback](../runbooks/bad-deploy-rollback.md).

## Validation

| Area        | Action                                           |
| ----------- | ------------------------------------------------ |
| CI          | Mirror → Trivy CRITICAL/HIGH → cosign            |
| Admission   | Kyverno + Binary Authorization                   |
| Edge        | HTTPS / DNS — [architecture](../architecture.md) |
| Reliability | Burn alert → PagerDuty → runbook URL             |

## Teardown pointer

When you finish a paid reference run, use [teardown](../runbooks/teardown.md). After destroy there is no live cluster until you rebuild Topics 01–16.
