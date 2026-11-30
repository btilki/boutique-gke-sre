# ADR 003 — Manual Argo CD sync

## Status

Accepted

## Context

Even on a single cluster, promotion should follow production-reference discipline. Operators should apply a change deliberately after review, not because a controller applied it ahead of the merge.

## Decision

Configure Argo CD Applications for **manual sync**. Operators run sync only after an intended PR has merged.

## Consequences

- **Positive:** Prevents surprise deploys after merge.
- **Negative:** An extra sync step, and Git can drift from the cluster until someone syncs.
- **Mitigation:** Run CI smoke checks after the documented sync step. Consider auto-sync only if a second non-prod cluster is added later.
