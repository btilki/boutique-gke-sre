# Runbook: cluster rebuild

**DR asset:** Full GKE cluster — [Architecture §12](../architecture.md#12-disaster-recovery)

> Use this when the cluster is lost but Terraform state and Git remain.

## Purpose

Rebuild the private-node GKE cluster (public API endpoint by default) and bring workloads back under GitOps control from Git.

## Prerequisites

- GCS Terraform state intact
- Git repo unchanged

## High-level steps

1. `terraform apply` — VPC (if needed), GKE, DNS, edge
2. Bootstrap Argo CD per [09-argocd-bootstrap.md](../guides/setup/09-argocd-bootstrap.md)
3. Sync platform policies (Kyverno, ESO, NetworkPolicy)
4. Sync applications; verify HTTPS on both hostnames

## Validation

```bash
dig +short boutique.biroltilki.art
dig +short argocd.boutique.biroltilki.art
curl -I https://boutique.biroltilki.art
curl -I https://argocd.boutique.biroltilki.art
```

## Further reading

- [getting-started.md](../guides/getting-started.md)
- Optional: `enable_backup_iac` in Terraform (default false; not on the closed path)
- [teardown.md](teardown.md)
