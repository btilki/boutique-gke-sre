# Architecture

## Context and goals

This repository is an **SRE** reference for running [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on GKE in GCP. The nodes are private; the Kubernetes API stays public.

The point of the reference is reliability **after deployment**: browse and checkout availability SLOs, multi-window burn-rate alerts, PagerDuty with runbook links, error-budget policy, and ordered teardown. GitOps, digest CI, Kyverno, and Binary Authorization are the delivery and safety vehicle — accurate and important, but secondary to the SRE story.

Hard rule: reliability signals must reach a human with a runbook before the error budget is gone. “Cluster exists” is not success.

This is a **closed reference architecture**. Topics **01–16** ran end to end; then GCP resources were destroyed. There is no live GKE cluster or public DNS from that run. What you see here is the design in Git.

Hostnames (offline until rebuild): `boutique.biroltilki.art` · `argocd.boutique.biroltilki.art`.

Controls: [security](security.md). Day-2 SRE ops: [operations](operations.md). Decisions: [ADR-001](adr/001-single-cluster.md), [002](adr/002-wif-over-sa-keys.md), [003](adr/003-manual-argocd-sync.md).

## System overview

Three parts work together:

| Part                | In the repo                                       | Job                                                                                    |
| ------------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------- |
| Foundation          | `terraform/`                                      | VPC, private-node GKE, DNS, ingress edge, WIF, Artifact Registry, Binary Authorization |
| Control             | `gitops/`                                         | Argo CD, ESO, Kyverno, NetworkPolicy, Boutique Helm                                    |
| Observability / SRE | `observability/` · `docs/runbooks/` · `docs/sre/` | OTel, Grafana, Cloud Monitoring SLOs/alerts, runbooks, game days                       |

One regional cluster. Namespaces isolate platform vs app (`boutique`, `argocd`, `observability`, `kyverno`, `external-secrets`) — not multi-cluster ([ADR-001](adr/001-single-cluster.md)).

### Component diagram

```mermaid
flowchart TB
  subgraph Git["Source of truth"]
    GH[GitHub]
  end

  subgraph CI["GitHub Actions — WIF on supply-chain"]
    GHA[Mirror · Trivy · cosign · digest PR]
  end

  subgraph GCP["GCP project boutique-gke"]
    AR[Artifact Registry]
    BA[Binary Authorization]
    SM[Secret Manager]
    CM[Cloud Monitoring]
    DNS[Cloud DNS]
    CA[Cloud Armor]

    subgraph GKE["GKE — private nodes, public API"]
      AC[Argo CD]
      KY[Kyverno]
      ESO[ESO]
      OB[Online Boutique]
      OT[OTel / Grafana]
    end
  end

  PD[PagerDuty]

  GH --> GHA --> AR
  GH --> AC
  AC --> OB
  ESO --> SM
  BA --> GKE
  OB --> OT --> CM --> PD
  CA --> OB
  DNS --> CA
```

### Delivery flow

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

**CI never syncs Argo CD.** Operators sync by hand after merge ([ADR-003](adr/003-manual-argocd-sync.md)). Detail: [deployment](guides/deployment.md).

## SRE signal path (lived Topics 13–14)

| Step       | What                                        | Where                                                                |
| ---------- | ------------------------------------------- | -------------------------------------------------------------------- |
| SLI / SLO  | Browse 99.9% · checkout 99.95% availability | Cloud Monitoring · Topic [13](guides/setup/13-observability-slos.md) |
| Burn alert | Multi-window burn-rate policies             | `observability/monitoring/alert-policies/`                           |
| Page       | PagerDuty Events API                        | Topic [14](guides/setup/14-pagerduty.md)                             |
| Human      | Runbook URL in the alert                    | [docs/runbooks/](runbooks/README.md)                                 |

Catalog and policy: [sre/slos/catalog.md](sre/slos/catalog.md) · [error-budget-policy.md](sre/error-budget-policy.md).

## Network and edge

- Private nodes; egress via Cloud NAT; **public** Kubernetes API (`enable_private_endpoint = false`)
- Dedicated static IPs and Google-managed certs for storefront and Argo CD
- Storefront Cloud Armor: console path on the closed run (Topic [15](guides/setup/15-cloud-armor.md)); Argo Armor Terraform defaults off

Limits: [security](security.md).

## Out of scope

- Multiple GCP projects or clusters
- Multi-region active-active
- Service mesh as default
- Custom Boutique application code
- Live demo today (stack torn down)
- Setup topics beyond **16**

## Related

- Rebuild: [guides/setup/](guides/setup/README.md) (Topics 01–16)
- Non-claims: [security.md](security.md)
- Evidence (history): [evidence/](evidence/README.md)
- Diagrams: [assets/diagrams/](../assets/diagrams/)
