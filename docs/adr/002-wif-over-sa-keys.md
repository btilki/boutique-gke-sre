# ADR 002 — WIF over service account keys

## Status

Accepted

## Context

GitHub Actions must reach GCP for Artifact Registry pushes and Terraform plan. Long-lived service account JSON keys in GitHub Secrets create rotation burden and a lasting credential that can leak.

## Decision

Use **Workload Identity Federation** with GitHub OIDC. **Prohibit** long-lived GCP service account JSON keys in GitHub Secrets.

## Consequences

- **Positive:** No key rotation burden, short-lived tokens, and an auditable trust binding between GitHub and GCP.
- **Negative:** More initial setup (pool, provider, and attribute conditions).
- **Mitigation:** Terraform `wif` module plus setup guide [07](../guides/setup/07-github-wif.md).
