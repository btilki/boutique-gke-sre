# Teardown — boutique-gke-sre

## Purpose

Safely decommission all boutique-gke-sre resources and stop billing, leaving **zero orphan** forwarding rules, IPs, clusters, or disks.

## When to use

- End of the platform lifecycle or a cost-control window
- Rebuild from scratch after a failed state
- Validate lifecycle documentation after Topics 01–16

**Do not run** this procedure on a cluster you intend to keep until you have read the destroy order below.

## Prerequisites

- Owner/editor on GCP project `boutique-gke`
- `kubectl` access if the cluster still exists
- If Redis/cart data matters: complete a restore-ready backup first ([redis-restore.md](redis-restore.md)). Optional Terraform backup flags (`enable_backup_iac`) are **not** part of the closed-path proof.
- [scripts/teardown/pre-destroy-checklist.sh](../../scripts/teardown/pre-destroy-checklist.sh)

## Architecture

Teardown reverses bootstrap in order: GitOps workloads, then load balancers, the cluster, network, DNS, and optionally the Terraform state bucket.

```
Argo Apps deleted → Ingress/LB released → GKE cluster destroyed
  → terraform destroy (VPC, NAT, DNS, IPs) → orphan scan → billing check
```

## Step-by-step implementation

1. **Scale down applications** — Delete or sync-to-empty Argo CD Applications: `boutique`, `observability`, `policies`
2. **Remove Ingress** — Ensure Kubernetes Ingress/Services are deleted so the GCE LB can release
3. **Wait** — Forwarding rules and backends can take 5–15 minutes to clear
4. **Drain decision** — Confirm PVC retention for Redis (manual/export backup, or discard)
5. **Pre-check:**
   ```bash
   ./scripts/teardown/pre-destroy-checklist.sh
   ```
6. **Terraform destroy:**
   ```bash
   cd terraform/environments/boutique
   terraform destroy
   ```
7. **Orphan scan:**
   ```bash
   ./scripts/teardown/orphan-resource-scan.sh
   ```
8. **State bucket** — Delete `gs://boutique-gke-tfstate` last if desired (optional retain for audit)

## Validation

```bash
gcloud compute instances list --project=boutique-gke
gcloud container clusters list --project=boutique-gke
gcloud compute forwarding-rules list --project=boutique-gke
gcloud compute addresses list --global --project=boutique-gke
dig +short boutique.biroltilki.art
dig +short argocd.boutique.biroltilki.art
```

**Expected:** Empty lists; both public DNS names **inactive** (empty `dig` or NXDOMAIN after zone delete). See [architecture.md](../architecture.md).

## Troubleshooting

| Symptom                         | Cause                    | Fix                                      |
| ------------------------------- | ------------------------ | ---------------------------------------- |
| `terraform destroy` fails on LB | Ingress still exists     | `kubectl delete ingress --all -A`; wait  |
| Orphan global IP                | Manual address not in TF | `gcloud compute addresses delete`        |
| NAT/router dependency           | Order                    | Destroy cluster first; see module README |
| Still billed for GKE            | Cluster remains          | `gcloud container clusters list`         |

## Common mistakes

- Destroying the VPC while the cluster still exists
- Deleting the state bucket before a successful destroy (lose tracking)
- Leaving a static IP reserved (monthly cost)

## Best practices

- Run the orphan scan twice (immediately and again after 24 hours)
- Document the destroy date for operational records
- Export Argo CD app manifests from Git — Git remains the source of truth

## Production considerations

- RTO for a full rebuild: hours — see [cluster-rebuild.md](cluster-rebuild.md)
- If `enable_backup_iac=true` was ever set: deactivate the backup plan, delete retained backups, then destroy

## Security considerations

- Revoke WIF bindings and CI service accounts if the repo is retired
- Remove PagerDuty integration keys from Secret Manager

## Further reading

- [guides/setup/16-smoke-validation.md](../guides/setup/16-smoke-validation.md)
- [getting-started](../guides/getting-started.md)
- [operations](../operations.md)
