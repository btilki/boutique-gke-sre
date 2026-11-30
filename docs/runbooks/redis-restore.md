# Runbook: Redis restore

**DR asset:** Cart Redis state — [Architecture §12](../architecture.md#12-disaster-recovery)

> Documented restore path. GKE Backup Terraform is not on the closed path — not part of Phase 8 closed-path proof.

## Purpose

Restore Redis persistence after data loss or corruption, so cart state can back checkout again.

## Prerequisites

- A recent GKE Backup (plan from `terraform/modules/backup` when `enable_backup_iac=true` — optional backup/monitoring IaC flags) or a documented snapshot
- A maintenance window; expect cart session loss for in-flight users

## High-level steps

1. Scale down `cartservice` to stop writes
2. Restore the Redis volume / namespace from GKE Backup via Console or `gcloud container backup-restore`
3. Verify the Redis pod is healthy
4. Scale `cartservice` back up; smoke-test the cart flow

## Further reading

- [teardown.md](teardown.md)
- [cluster-rebuild.md](cluster-rebuild.md)
