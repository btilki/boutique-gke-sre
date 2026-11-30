# Implementation plan (slim)

Optional background on **how the build was sequenced**. This page is not a rebuild guide.

| Need                  | Go here                                                                                          |
| --------------------- | ------------------------------------------------------------------------------------------------ |
| Why a choice was made | [ADRs](../adr/README.md)                                                                         |
| What the system is    | [architecture](../architecture.md) · [security](../security.md) · [operations](../operations.md) |
| How to rebuild        | [setup 01–16](setup/README.md)                                                                   |
| How to promote        | [deployment](deployment.md)                                                                      |

## Goal

Ship a **closed SRE reference** for Online Boutique on one private-node GKE cluster where:

- Reliability **after deployment** is proven: availability SLOs → burn alerts → PagerDuty → runbooks.
- **Git** holds desired state, Argo CD reconciles it, and operators sync by hand ([ADR-003](../adr/003-manual-argocd-sync.md)).
- GitHub Actions mirrors, scans, and signs images, then opens **digest PRs** — it does not sync the cluster ([ADR-002](../adr/002-wif-over-sa-keys.md)).
- After proof, **teardown** stops GCP cost ([teardown](../runbooks/teardown.md)).

## Done means

For the closed reference run, “done” meant:

1. Foundation up (APIs, remote state, VPC, GKE, DNS, TLS, WIF, Artifact Registry, Binary Authorization).
2. Argo CD + ESO + Kyverno before Boutique (Phase 4 gate).
3. Digest path works; storefront and Argo CD HTTPS when live.
4. Browse/checkout availability SLOs, burn alerts, and PagerDuty with runbook links.
5. One executed game day (03) with documented honesty gaps; ordered teardown with orphan scan.

Proof screenshots: [README — Proof](../../README.md#proof).

## Phase map → setup topics

This is the build order used for the reference. Use the setup topics for CLI steps — not this page.

| Phase | What it delivered                                | Setup topics                                                                 | Key ADRs                                |
| ----: | ------------------------------------------------ | ---------------------------------------------------------------------------- | --------------------------------------- |
|     1 | Project APIs, remote state, VPC/NAT              | [01](setup/01-gcp-project-apis.md)–[03](setup/03-vpc-nat.md)                 | [001](../adr/001-single-cluster.md)     |
|     2 | GKE, DNS, ingress TLS                            | [04](setup/04-gke-cluster.md)–[06](setup/06-ingress-tls.md)                  | —                                       |
|     3 | WIF, Artifact Registry, Binary Authorization     | [07](setup/07-github-wif.md)–[08](setup/08-artifact-registry-binary-auth.md) | [002](../adr/002-wif-over-sa-keys.md)   |
|     4 | Argo CD, ESO, Kyverno (**gate before Boutique**) | [09](setup/09-argocd-bootstrap.md)–[11](setup/11-kyverno-policies.md)        | [003](../adr/003-manual-argocd-sync.md) |
|     5 | Boutique digest deploy                           | [12](setup/12-boutique-deploy.md)                                            | —                                       |
|     6 | Observability + availability SLOs + burn alerts  | [13](setup/13-observability-slos.md)                                         | —                                       |
|     7 | PagerDuty, Cloud Armor, smoke                    | [14](setup/14-pagerduty.md)–[16](setup/16-smoke-validation.md)               | —                                       |
|     8 | Ordered teardown                                 | [teardown](../runbooks/teardown.md)                                          | —                                       |

Phases **1–8** (Topics **01–16** + teardown) were executed for the closed reference. There are **no** setup topics beyond **16**.

## Milestones (historical)

| Milestone         | After      | Signal                         |
| ----------------- | ---------- | ------------------------------ |
| Cluster reachable | Phase 2    | Nodes Ready                    |
| Platform complete | Phase 4    | Argo + ESO + Kyverno           |
| App + digests     | Phase 5    | Boutique Healthy/Synced        |
| Reliability path  | Phases 6–7 | SLO burn → PagerDuty → runbook |
| Clean teardown    | Phase 8    | Destroy ordered; orphan scan   |

## Scope reminder

**In:** one project, one region, one cluster, digest GitOps, availability SLOs + paging, short paid window then teardown.

**Out:** multi-cluster HA, latency SLOs as lived proof, 24×7 ops, live demo today.

More: [architecture — out of scope](../architecture.md#out-of-scope) · [security — not claimed](../security.md#what-is-intentionally-not-claimed).

## How to read this repo

1. Skim [README](../../README.md) → [architecture](../architecture.md) → [operations](../operations.md).
2. Open ADRs for decisions you care about.
3. Rebuild with [setup](setup/README.md); promote with [deployment](deployment.md).
4. Use this page only if you want the **phase story** behind that order.
