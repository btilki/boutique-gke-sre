# ADR 001 — Single GCP project and cluster

## Status

Accepted

## Context

This platform needs a clear trade-off between environment isolation and operational simplicity. A multi-project or multi-cluster layout would harden blast-radius boundaries, but it would also multiply Terraform, cost, and day-2 work for a single production SRE reference.

## Decision

Use **one GCP project** (`boutique-gke`) and **one regional GKE cluster**. Nodes stay private. The Kubernetes API endpoint stays public. Isolate workloads with Kubernetes namespaces, not with extra clusters or projects.

## Consequences

- **Positive:** Lower cost, simpler Terraform, and faster bootstrap or teardown for the closed reference path.
- **Negative:** No hard blast-radius wall between “environments.” Patterns here must be adapted deliberately when you move to multi-env designs.
- **Control plane:** `enable_private_endpoint = false` in `terraform/modules/gke`. Master authorized networks are not configured.
- **Mitigation:** Document the extension path in the repository-structure rule. Keep manual Argo sync and policy gates as production discipline on this single cluster.
