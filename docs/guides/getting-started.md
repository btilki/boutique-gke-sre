# Getting started

Short path to **rebuild** this SRE platform. The last run was **torn down**, so you create GCP resources again. System map: [architecture](../architecture.md). Controls: [security](../security.md). Day-2: [operations](../operations.md).

**Full steps:** follow [`docs/guides/setup/`](setup/README.md) topics **01 → 16**. That is the closed reference path. This page is only the overview; the setup guides have the CLI detail.

SRE spine on the rebuild path: Topics **13** (availability SLOs + burn alerts), **14** (PagerDuty), and **16** (smoke). Delivery spine: Topics **07–12** (WIF, Artifact Registry / Binary Authorization, Argo CD, ESO, Kyverno, Boutique).

Optional background on why the work was ordered this way: [implementation plan](implementation-plan.md) (phase map only — not a rebuild guide).

## Prerequisites

| Need         | Notes                                                                           |
| ------------ | ------------------------------------------------------------------------------- |
| GCP project  | `boutique-gke` (or your project id) with billing                                |
| Region       | `europe-west1`                                                                  |
| CLI tools    | Terraform ≥ 1.5, `kubectl`, `helm`, `gcloud`, Docker                            |
| GitHub       | Repo + Actions; OIDC trust for WIF (Topic 07)                                   |
| DNS          | Zone `biroltilki.art` (or yours) that can delegate to Cloud DNS                 |
| PagerDuty    | Service + Events API key for Topic 14                                           |
| Local checks | Root [`Makefile`](../../Makefile) — `make help`, `make lint`, `make docs-check` |

## Bootstrap order

1. [01 GCP project and APIs](setup/01-gcp-project-apis.md)
2. [02 Terraform remote state](setup/02-terraform-remote-state.md)
3. [03 VPC + NAT](setup/03-vpc-nat.md)
4. [04 GKE cluster](setup/04-gke-cluster.md)
5. [05 Cloud DNS](setup/05-cloud-dns.md)
6. [06 Ingress + TLS](setup/06-ingress-tls.md)
7. [07 GitHub WIF](setup/07-github-wif.md)
8. [08 Artifact Registry + Binary Authorization](setup/08-artifact-registry-binary-auth.md)
9. [09 Argo CD bootstrap](setup/09-argocd-bootstrap.md)
10. [10 External Secrets](setup/10-external-secrets.md)
11. [11 Kyverno](setup/11-kyverno-policies.md)
12. [12 Boutique deploy](setup/12-boutique-deploy.md)
13. [13 Observability + SLOs](setup/13-observability-slos.md)
14. [14 PagerDuty](setup/14-pagerduty.md)
15. [15 Cloud Armor](setup/15-cloud-armor.md)
16. [16 Smoke validation](setup/16-smoke-validation.md)

Index: [setup/README.md](setup/README.md). Tear down: [teardown runbook](../runbooks/teardown.md).

**Phase 4 gate:** Topics 09–11 must complete before Boutique (Topic 12).

## Verify

| Check             | Where                                           |
| ----------------- | ----------------------------------------------- |
| Topic gates       | Exit checks inside each setup topic             |
| Argo health       | Apps Synced/Healthy                             |
| Availability SLOs | Cloud Monitoring · Topic 13                     |
| Paging            | Test alert → PagerDuty → runbook URL · Topic 14 |
| Smoke             | Topic 16                                        |

Next: [deployment](deployment.md). Phase story: [implementation plan](implementation-plan.md). Day-2: [operations](../operations.md).
