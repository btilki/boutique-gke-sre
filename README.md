# boutique-gke-sre

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.5-purple.svg)](https://www.terraform.io/)
[![GKE](https://img.shields.io/badge/GKE-private--node-4285F4.svg)](https://cloud.google.com/kubernetes-engine)
[![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF.svg)](https://github.com/features/actions)
[![Argo CD](https://img.shields.io/badge/GitOps-Argo%20CD-EF7B4D.svg)](https://argo-cd.readthedocs.io/)
[![Maturity](https://img.shields.io/badge/maturity-reference%20%28torn%20down%29-blue.svg)](docs/architecture.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

This repository is an **SRE** reference for running [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on GKE in GCP. Worker nodes stay private, while the Kubernetes API remains publicly reachable so operators can manage the cluster without a bastion for day-to-day work.

The reference focuses on reliability **after deployment**: availability SLOs, error budgets, multi-window burn-rate alerts, PagerDuty pages that include runbook links, honest game-day notes, and an ordered teardown path. GitOps and supply-chain controls (Trivy, cosign, digest PRs, Kyverno, Binary Authorization) still matter — they are how software reaches the cluster safely — but they support the SRE story rather than replace it.

The hard rule is simple: reliability signals must reach a human with a **runbook** before the error budget is gone. A cluster that merely exists is not success.

This is a **closed reference architecture**. Setup Topics **01–16** ran end to end, then the GCP resources were destroyed, so there is no live GKE cluster or public DNS left from that run.

Author: [Birol Tilki](https://www.linkedin.com/in/birol-tilki-48731326/) — designed, operated, and tore down this reference (Topics 01–16; Game day 03 evidence dated 2026-07-04).

**Hostnames (offline until rebuild):** `boutique.biroltilki.art` · `argocd.boutique.biroltilki.art`

## Problem

Shipping Online Boutique onto a cluster is rarely the hard part. The harder problem is knowing when browse or checkout is burning error budget, routing that signal to a person who has a runbook, and proving that the supply chain never left `:latest` tags or unsigned images on the path. A successful Terraform apply alone does not prove that story.

## SRE at a glance

Lived Topics **13–14** path (verify in files; detail: [operations](docs/operations.md)):

| Signal                    | What                           | Link                                                                                         |
| ------------------------- | ------------------------------ | -------------------------------------------------------------------------------------------- |
| Browse availability SLO   | 99.9% / 30d                    | [Topic 13](docs/guides/setup/13-observability-slos.md) · [catalog](docs/sre/slos/catalog.md) |
| Checkout availability SLO | 99.95% / 30d                   | same                                                                                         |
| Burn-rate alerts          | Multi-window → PagerDuty       | [burn-rate-alerting](docs/sre/slos/burn-rate-alerting.md)                                    |
| Paging                    | Events API + runbook URL       | [Topic 14](docs/guides/setup/14-pagerduty.md)                                                |
| Runbooks                  | Alert-linked procedures        | [docs/runbooks/](docs/runbooks/README.md)                                                    |
| Error budget              | Freeze thresholds              | [error-budget-policy](docs/sre/error-budget-policy.md)                                       |
| Game day honesty          | 03 executed; 01/02/04 deferred | [STATUS](docs/sre/game-days/reports/STATUS.md)                                               |

## Architecture at a glance

The platform uses one regional GKE cluster with private nodes and a public API endpoint. Git is the source of truth, and operators sync Argo CD by hand after review. OpenTelemetry and Cloud Monitoring feed the SLOs, while burn-rate alerts page on-call through PagerDuty.

```mermaid
flowchart LR
  GH[GitHub Actions] -->|digest PR only| Git[(Git)]
  GH -->|WIF push sign| AR[Artifact Registry]
  Git -->|pull| Argo[Argo CD]
  Argo --> Boutique[boutique]
  Boutique --> OBS[OTel / Monitoring]
  OBS --> PD[PagerDuty]
  Users((Users)) -->|HTTPS TLS + Armor| Boutique
```

More: [architecture](docs/architecture.md). Decisions: [ADR-001](docs/adr/001-single-cluster.md) · [002](docs/adr/002-wif-over-sa-keys.md) · [003](docs/adr/003-manual-argocd-sync.md).

## Proof

The screenshots below come from the period when the stack was live. The full catalog lives under [`docs/evidence/`](docs/evidence/README.md). Hostnames stay offline until you rebuild, so treat these images as historical proof rather than a live demo.

| Status                        | Examples                                                                                                                      |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Proven in screenshots         | Storefront HTTPS, Argo Healthy/Synced, `build-scan-sign`, availability SLOs; more in evidence                                 |
| Documented, no screenshot yet | Digest PR diff, Kyverno deny of `:latest`, Argo OutOfSync → Sync, Binary Authorization deny on `redis-cart`, teardown console |
| Not claimed on closed path    | Game days 01/02/04; latency SLOs as operated proof                                                                            |

**Storefront** — `https://boutique.biroltilki.art` over HTTPS (when live):

![Online Boutique storefront over HTTPS](assets/diagrams/boutique-storefront-https.png)

**Argo CD** — Applications Healthy / Synced:

![Argo CD applications healthy and synced](assets/diagrams/argocd-applications-healthy-synced.png)

**GitHub Actions** — `build-scan-sign` succeeded (Trivy → push → cosign):

![GitHub Actions build-scan-sign success](assets/diagrams/github-actions-build-scan-sign-success.png)

**SLOs** — browse and checkout availability in Cloud Monitoring:

![Browse and checkout SLO dashboard](assets/diagrams/slo-browse-checkout.png)

More: Kyverno, Binary Authorization, PagerDuty test incident, Grafana, Cloud Trace, Cloud Armor — [`docs/evidence/`](docs/evidence/README.md).

## Tradeoffs / what I would change for real production

- **Public Kubernetes API** — nodes are private, but the control plane is not. A hardened rebuild would use a private endpoint and master authorized networks ([security](docs/security.md)).
- **Single cluster** — appropriate for a cost-capped reference, but it is not true environment isolation.
- **`redis-cart` attestation gap** — Game day 03 showed Binary Authorization blocking an unsigned restore, and the PagerDuty acknowledge path was not exercised in that run.
- **Storefront Cloud Armor** was applied as a console procedure on the closed run; Argo Armor Terraform remains off by default.
- **NetworkPolicy** may not be enforced by the CNI until Dataplane V2 or Calico is pinned in the cluster module.

Do **not** call this production-ready. The honest limits live in [security](docs/security.md).

## Where to start

| I want to…                      | Read                                                                                                                                     |
| ------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Skim the project in ~10 minutes | This README → [architecture](docs/architecture.md) → [SRE at a glance](#sre-at-a-glance) → [ADR-003](docs/adr/003-manual-argocd-sync.md) |
| Design / reliability review     | [operations](docs/operations.md) · [security](docs/security.md) · [evidence](docs/evidence/README.md)                                    |
| Rebuild end to end              | [getting-started](docs/guides/getting-started.md) · [setup 01–16](docs/guides/setup/README.md) · [teardown](docs/runbooks/teardown.md)   |

### Documentation map

| Doc                                                       | Job                          |
| --------------------------------------------------------- | ---------------------------- |
| [architecture](docs/architecture.md)                      | System map                   |
| [security](docs/security.md)                              | Controls + non-claims        |
| [operations](docs/operations.md)                          | Day-2 SRE ops                |
| [getting-started](docs/guides/getting-started.md)         | Rebuild overview             |
| [deployment](docs/guides/deployment.md)                   | Digest promote + manual sync |
| [implementation-plan](docs/guides/implementation-plan.md) | Slim phase map (01–16)       |
| [setup/](docs/guides/setup/README.md)                     | Rebuild ledger               |
| [runbooks/](docs/runbooks/README.md)                      | Alert procedures             |
| [adr/](docs/adr/README.md)                                | Decisions                    |

## Tech stack

| Area                | Tools used in this repo                                                               |
| ------------------- | ------------------------------------------------------------------------------------- |
| Cloud               | GCP `europe-west1` · Terraform ≥ 1.5 · project `boutique-gke`                         |
| Delivery / GitOps   | Argo CD (manual sync) · Helm · GitHub Actions + WIF · Artifact Registry               |
| Policy / edge       | Kyverno · ESO · Secret Manager · NetworkPolicy · Binary Authorization · Cloud Armor   |
| Observability / SRE | OTel · Cloud Trace · Managed Prometheus · Grafana · Cloud Monitoring SLOs · PagerDuty |

## Repo map

![Boutique GKE SRE — Repository Map and Navigation](assets/boutique-gke-sre-repository-map.png)

```text
boutique-gke-sre/
├── terraform/       # GCP IaC
├── gitops/          # Argo CD apps, Kyverno, NetworkPolicy, Boutique Helm
├── observability/   # OTel, Grafana, SLO / alert YAML
├── docs/            # Pillars, guides, setup 01–16, runbooks, SRE artifacts
├── scripts/         # Bootstrap checks, game days, teardown helpers
├── tests/           # Policy and manifest validation
└── .github/         # CI workflows (WIF on supply-chain)
```

## Quick clone

```bash
git clone https://github.com/btilki/boutique-gke-sre.git
cd boutique-gke-sre
```

Do not provision GCP from this README. Rebuild through [`docs/guides/setup/`](docs/guides/setup/README.md), destroy with [`docs/runbooks/teardown.md`](docs/runbooks/teardown.md), and validate local CLI tools with `./scripts/bootstrap/validate-prereqs.sh`.

## License · Related

- Security: [`docs/security.md`](docs/security.md)
- License: [`LICENSE`](LICENSE) (Apache 2.0)

| Repository             | Link                                                      |
| ---------------------- | --------------------------------------------------------- |
| Google Online Boutique | https://github.com/GoogleCloudPlatform/microservices-demo |
| boutique-eks-gitops    | https://github.com/btilki/boutique-eks-gitops             |
| boutique-aks-devsecops | https://github.com/btilki/boutique-aks-devsecops          |
