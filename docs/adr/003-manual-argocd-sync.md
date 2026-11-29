# ADR 003 — Manual Argo CD sync

## Status

Accepted

## Context

Even on a single cluster, promotion should follow production-reference discipline: operators apply a change on purpose after review, not because a controller raced ahead of the merge.

## Decision

Argo CD Applications use **manual sync**. Operators sync deliberately after a PR merges.

## Consequences

- **Positive:** Prevents surprise deploys after merge.
- **Negative:** An extra sync step, and Git can drift from the cluster until someone syncs.
- **Mitigation:** Run CI smoke checks after the documented sync step. Consider auto-sync only if a second non-prod cluster is added later.
