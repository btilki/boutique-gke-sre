# ADR 001 — Single GCP project and cluster

## Status

Accepted

## Context

This platform must balance environment isolation against operational simplicity. A multi-project or multi-cluster layout would tighten blast-radius boundaries, but it would also multiply Terraform surface area, cost, and day-2 work for a single production SRE reference.

## Decision

Run **one GCP project** (`boutique-gke`) and **one regional GKE cluster**. Worker nodes stay private while the Kubernetes API endpoint remains public. Isolate workloads with Kubernetes namespaces instead of adding clusters or projects.

## Consequences

- **Positive:** Lower cost, simpler Terraform, and faster bootstrap or teardown for the closed reference path.
- **Negative:** There is no hard blast-radius wall between logical “environments,” so you must adapt these patterns deliberately when you move to multi-env designs.
- **Control plane:** `enable_private_endpoint = false` in `terraform/modules/gke`. Master authorized networks are not configured.
- **Mitigation:** Document the extension path in the repository-structure rule. Keep manual Argo sync and policy gates as production discipline on this single cluster.
