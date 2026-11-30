# Security

This page describes the **controls for the closed GKE SRE reference** — what you can verify in Git versus what remains design intent. Security is the delivery vehicle; the product of the reference is reliability after deploy ([architecture](architecture.md) · [operations](operations.md)).

How to read this page:

- **In the repo** — you can open a file and verify it.
- **Design intent** — the reference aimed for this outcome; a rebuild may still need a setting turned on.

Related: [ADR-002](adr/002-wif-over-sa-keys.md) (WIF), [003](adr/003-manual-argocd-sync.md) (manual sync). See [What is intentionally not claimed](#what-is-intentionally-not-claimed).

## Threat posture

**Design intent:** A cost-capped **closed SRE reference** that uses production-oriented GitOps and security patterns inside one GCP project. It is not a multi-tenant SaaS platform and not a regulated production estate. The cluster was deleted after Topics 01–16, so today the repository is proof and reusable configuration — not a live target.

**In the repo:** Supply-chain workflows need a rebuilt WIF pool and Artifact Registry (Topics 07–08). There is no live federation after teardown.

**Design intent:** People with GCP owner rights are still trusted. The focus is **who may deploy**, **how images get into Git**, and **that burn alerts page a human** — not a full zero-trust model against every insider.

## What the closed reference proved (Topics 01–16)

- Terraform foundation: VPC, private-node GKE (public API), Cloud DNS, ingress TLS, WIF, Artifact Registry, Binary Authorization
- Argo CD (manual sync), ESO + Secret Manager, Kyverno Enforce baseline, NetworkPolicy manifests
- Digest-only Boutique Helm; storefront and Argo CD over HTTPS when the stack was live
- Browse and checkout **availability** SLOs; burn-rate alerts with runbook URLs; PagerDuty test path
- Storefront Cloud Armor (console); Game day 03 executed (PagerDuty acknowledge / alert path not verified); ordered teardown

## Identity and access

### In the repo

| Control                                                                        | Where                                                                                                        |
| ------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| GitHub Actions → GCP via **WIF** (no long-lived SA JSON keys for supply-chain) | `terraform/` WIF module · Topic [07](guides/setup/07-github-wif.md) · [ADR-002](adr/002-wif-over-sa-keys.md) |
| CI can push/sign images; it does **not** sync Argo CD                          | `.github/workflows/` · [deployment](guides/deployment.md) · [ADR-003](adr/003-manual-argocd-sync.md)         |
| Workload Identity for in-cluster GCP access                                    | GKE module · ESO bindings                                                                                    |
| Manual Argo CD sync after merge                                                | Topic [09](guides/setup/09-argocd-bootstrap.md)                                                              |

### Design intent

- Operators still run Terraform and hold cluster admin for bootstrap. That split is intentional and sits outside the CI role.
- Keeping the cosign private key in GitHub secrets is a **reference limit** (long-lived material). Prefer a stronger key store on a hardened rebuild.

## Supply chain

### In the repo

| Stage   | What it does                                                                                            |
| ------- | ------------------------------------------------------------------------------------------------------- |
| Mirror  | Pull Online Boutique images into Artifact Registry                                                      |
| Scan    | **Trivy** fails on **CRITICAL** and **HIGH**                                                            |
| Sign    | **cosign** sign + attest by digest                                                                      |
| Promote | Digest-only PR into `gitops/apps/boutique/values-images.yaml`                                           |
| Admit   | **Binary Authorization** at deploy; **Kyverno** digest / probes / resources / labels / ESO-only secrets |

Workflows: `.github/workflows/build-scan-sign.yml`, `manifest-digest-pr.yml`. Policies: `gitops/policies/kyverno/`. Topics [08](guides/setup/08-artifact-registry-binary-auth.md), [11](guides/setup/11-kyverno-policies.md), [12](guides/setup/12-boutique-deploy.md).

### Design intent / limits

| Limit                                                                                          | Where                                                                                              |
| ---------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| Project Binary Authorization default is allow + dry-run; **this cluster** requires attestation | Binary Authorization module                                                                        |
| `redis-cart` was not attested; Game day 03 restore hit a Binary Authorization deny             | [game-days](sre/game-days/README.md) · [postmortem](sre/postmortems/2026-07-04-redis-cart-down.md) |
| Cosign key in GitHub secrets                                                                   | Workflows README · this page                                                                       |

## Admission and runtime

### In the repo

- Kyverno ClusterPolicies (Enforce on the closed path): digest-only, probes, requests/limits, NetworkPolicy labels, block plain Secrets
- Offline tests: `make kyverno-test` · `tests/kyverno/`
- NetworkPolicy manifests in `gitops/policies/network-policies/`

### Design intent

- The GKE module does **not** pin Dataplane V2 or Calico. Kyverno can require the namespace label, but that alone does **not** prove the CNI drops packets.

## Secrets

### In the repo

- Secret Manager + ESO — Topic [10](guides/setup/10-external-secrets.md)
- Kyverno blocks unmanaged plain `Secret` resources
- Rule: no raw secrets in `gitops/` — references only
- Terraform uses gitignored `terraform.tfvars` / backend config
- gitleaks in pre-commit

## Network and edge

### In the repo

| Layer     | Evidence                                                                                                                   |
| --------- | -------------------------------------------------------------------------------------------------------------------------- |
| **TLS**   | Google-managed certs · Topic [06](guides/setup/06-ingress-tls.md)                                                          |
| **DNS**   | Cloud DNS · Topic [05](guides/setup/05-cloud-dns.md)                                                                       |
| **Armor** | Storefront console path Topic [15](guides/setup/15-cloud-armor.md); Argo Armor TF `enable_argocd_armor = false` by default |
| **API**   | Public Kubernetes API; private nodes                                                                                       |

### Design intent

- A hardened rebuild would set a private API endpoint and master authorized networks.
- Broad node OAuth scope (`cloud-platform`) is a reference compromise.

## What is intentionally not claimed

- “This is production-ready.” It is a **production reference** on one cluster.
- “Reliability stops at deploy.” The lived story is SLOs → burn → PagerDuty → runbooks.
- “CI syncs the cluster.” CI opens digest PRs only.
- “Binary Authorization and Kyverno closed every gap.” See `redis-cart` and the NetworkPolicy CNI pin.
- “The API is private because the nodes are private.” Nodes are private; the control plane endpoint is public.
- Latency SLOs, extra game days (01/02/04), or GKE Backup IaC as part of the closed path — **not claimed**.

## Reporting vulnerabilities

Report issues in docs, IaC, workflows, or manifests responsibly.

**Contact:** Open a private [GitHub Security Advisory](https://github.com/btilki/boutique-gke-sre/security/advisories). Do not open a public issue for exploitable vulnerabilities.
