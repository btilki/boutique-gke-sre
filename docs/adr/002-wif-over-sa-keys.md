# ADR 002 — WIF over service account keys

## Status

Accepted

## Context

GitHub Actions needs authenticated access to GCP for Artifact Registry pushes and Terraform plan jobs. Storing long-lived service account JSON keys in GitHub Secrets adds rotation overhead and leaves a durable credential that can leak.

## Decision

Use **Workload Identity Federation** with GitHub OIDC. **Prohibit** long-lived GCP service account JSON keys in GitHub Secrets.

## Consequences

- **Positive:** No key rotation burden, short-lived tokens, and an auditable trust binding between GitHub and GCP.
- **Negative:** More initial setup (pool, provider, and attribute conditions).
- **Mitigation:** Terraform `wif` module plus setup guide [07](../guides/setup/07-github-wif.md).
