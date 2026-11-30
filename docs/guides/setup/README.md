# Setup guides — boutique-gke-sre

Audience: Implementer
Authority: This directory is the **single source of truth** for bootstrap. If README, chat, or scripts conflict with `docs/guides/setup/`, this guide wins.

[Architecture](../../architecture.md) · [Getting started](../getting-started.md) · [Implementation plan](../implementation-plan.md)

> **Reference status:** This is a closed reference. Topics **01–16** and teardown are complete, and there is no live GKE cluster or public DNS from that run. Follow topics **01 → 16** in order unless you stop early—in that case, still follow [teardown](../../runbooks/teardown.md). Do not assume a cluster already exists just because the repository is complete in Git.

**Target DNS names** (offline until rebuild — see [architecture.md](../../architecture.md)):

- `boutique.biroltilki.art`
- `argocd.boutique.biroltilki.art`

---

## Topic sequence (closed path: 01–16)

| #   | Topic                           | Guide                                                                      | Est.   | Phase      | Status   |
| --- | ------------------------------- | -------------------------------------------------------------------------- | ------ | ---------- | -------- |
| 1   | GCP project and APIs            | [01-gcp-project-apis.md](01-gcp-project-apis.md)                           | 30 min | 1          | Complete |
| 2   | Terraform remote state          | [02-terraform-remote-state.md](02-terraform-remote-state.md)               | 45 min | 1          | Complete |
| 3   | VPC, subnets, Cloud NAT         | [03-vpc-nat.md](03-vpc-nat.md)                                             | 1 h    | 1          | Complete |
| 4   | GKE cluster                     | [04-gke-cluster.md](04-gke-cluster.md)                                     | 1–2 h  | 2          | Complete |
| 5   | Cloud DNS + NS delegation       | [05-cloud-dns.md](05-cloud-dns.md)                                         | 45 min | 2          | Complete |
| 6   | Static IP + TLS                 | [06-ingress-tls.md](06-ingress-tls.md)                                     | 1 h    | 2          | Complete |
| 7   | GitHub WIF                      | [07-github-wif.md](07-github-wif.md)                                       | 1 h    | 3          | Complete |
| 8   | Artifact Registry + Binary Auth | [08-artifact-registry-binary-auth.md](08-artifact-registry-binary-auth.md) | 1 h    | 3          | Complete |
| 9   | Argo CD bootstrap               | [09-argocd-bootstrap.md](09-argocd-bootstrap.md)                           | 1 h    | 4 **gate** | Complete |
| 10  | ESO + Secret Manager            | [10-external-secrets.md](10-external-secrets.md)                           | 45 min | 4          | Complete |
| 11  | Kyverno policies                | [11-kyverno-policies.md](11-kyverno-policies.md)                           | 45 min | 4          | Complete |
| 12  | Boutique deploy                 | [12-boutique-deploy.md](12-boutique-deploy.md)                             | 1 h    | 5          | Complete |
| 13  | Observability + SLOs            | [13-observability-slos.md](13-observability-slos.md)                       | 2 h    | 6          | Complete |
| 14  | PagerDuty                       | [14-pagerduty.md](14-pagerduty.md)                                         | 1 h    | 7          | Complete |
| 15  | Cloud Armor                     | [15-cloud-armor.md](15-cloud-armor.md)                                     | 45 min | 7          | Complete |
| 16  | Smoke + SRE verification        | [16-smoke-validation.md](16-smoke-validation.md)                           | 1 h    | 7–8        | Complete |

Status values: Not started · In progress · Complete

Each guide uses the same SETUP structure: Goal, Why, Prerequisites, Commands, Expected output, Validation, Common problems, Recovery, Best practices, Security notes, and Next step.

**Phase 4 gate:** Topics 09–11 (Argo CD, ESO, Kyverno) must complete before deploying Boutique (topic 12).

A full live execution through topic 16 was completed before teardown removed the stack.

### Dependency graph

```
01 → 02 → 03 → 04 → 05 → 06
                ↓
07 → 08 → 09 → 10 → 11 → 12 → 13 → 14 → 15 → 16
```

Topics 7–8 can start after topic 4 (in parallel with 5–6).

### Terraform phases

| Phase | Topics | Terraform modules applied                                                     |
| ----- | ------ | ----------------------------------------------------------------------------- |
| 1     | 01–03  | `project_apis`, `time_sleep`, `networking` (use `-target` in topic 03)        |
| 2     | 04–06  | `gke`, `ingress_edge`, `dns`                                                  |
| 3     | 07–08  | `wif`, `artifact_registry`, `binary_authorization`                            |
| 4+    | 09–16  | GitOps / Console (Argo CD, ESO, Kyverno, observability, paging, Armor, smoke) |

There are **no** setup topics beyond **16**.

---

## Related docs

- [Getting started](../getting-started.md)
- [Architecture](../../architecture.md) (hostnames)
- [Teardown](../../runbooks/teardown.md)
- [Operations](../../operations.md)

## Collaboration

Work through each guide step by step, and confirm completion before you move on to the next topic.

After topic 16, see [teardown](../../runbooks/teardown.md).
