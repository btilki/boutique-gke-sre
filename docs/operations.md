# Operations

Day-2 guide for the **boutique-gke-sre** reference. This page explains **how to operate** reliability when a cluster exists. Step-by-step alert procedures live in [`docs/runbooks/`](runbooks/README.md).

**Current state:** The closed reference was **torn down**, so there is no live GKE today. The steps below describe the intended lifecycle once you rebuild. Start with [getting-started](guides/getting-started.md) · [setup 01–16](guides/setup/README.md). Phase map: [implementation plan](guides/implementation-plan.md).

Related: [architecture](architecture.md) · [security](security.md) · [deployment](guides/deployment.md).

## Day-2 overview

**In the repo**

| Topic        | How it works                                                                        |
| ------------ | ----------------------------------------------------------------------------------- |
| Who deploys  | Argo CD applies `gitops/`; GitHub Actions updates digests only                      |
| Sync gate    | **Manual** Argo CD sync after merge ([ADR-003](adr/003-manual-argocd-sync.md))      |
| Reliability  | Availability SLOs → multi-window burn alerts → PagerDuty → runbook                  |
| Error budget | Thresholds and freeze rules in [error-budget-policy.md](sre/error-budget-policy.md) |

**Daily rhythm:** Merge a digest PR, sync Argo by hand, confirm storefront health, watch SLO burn and PagerDuty, and open the linked runbook if you are paged.

A page without a runbook URL is incomplete operations work — fix the alert documentation, not only the symptom.

## SRE signal path

Lived on Topics [13](guides/setup/13-observability-slos.md)–[14](guides/setup/14-pagerduty.md):

| Alert (examples)             | Runbook                                                                 |
| ---------------------------- | ----------------------------------------------------------------------- |
| `browse-availability-burn`   | [browse-availability-burn.md](runbooks/browse-availability-burn.md)     |
| `checkout-availability-burn` | [checkout-availability-burn.md](runbooks/checkout-availability-burn.md) |
| `uptime-check-failed`        | [uptime-check-failed.md](runbooks/uptime-check-failed.md)               |
| `bad-deploy-rollback`        | [bad-deploy-rollback.md](runbooks/bad-deploy-rollback.md)               |
| `redis-cart-down`            | [redis-cart-down.md](runbooks/redis-cart-down.md)                       |

SLO catalog: [sre/slos/catalog.md](sre/slos/catalog.md). Burn design: [sre/slos/burn-rate-alerting.md](sre/slos/burn-rate-alerting.md).

**Not on the closed path:** latency burn policies and related YAML exist under `observability/` as design intent only. They are not claimed as operated and should not be treated as rebuild gates.

## Deploy and promote

Short path — detail in [deployment](guides/deployment.md).

1. **Images:** GitHub Actions mirror → Trivy → Artifact Registry → cosign (Topics 07–08 · 12).
2. **Digest PR:** Merge updates `gitops/apps/boutique/values-images.yaml`.
3. **Apply:** Manual Sync of the `boutique` Application in Argo CD.
4. **Smoke:** Topic [16](guides/setup/16-smoke-validation.md).

**Do not** rely on `kubectl set image` or Argo History Rollback alone for lasting fixes. On the next sync, Git wins and those hotfixes disappear.

## Rollback

Prefer **`git revert`** (or a known-good digest commit) so Git stays the record of truth.

| Situation             | Short action                                                           | More                                                                                              |
| --------------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Bad digest            | Revert PR; manual Argo sync                                            | [bad-deploy-rollback.md](runbooks/bad-deploy-rollback.md)                                         |
| Policy blocked deploy | Fix digest / attestation / Kyverno labels in Git                       | [security](security.md)                                                                           |
| Cart / Redis down     | Follow Redis runbooks; Binary Authorization may block unsigned restore | [redis-cart-down.md](runbooks/redis-cart-down.md) · [redis-restore.md](runbooks/redis-restore.md) |

## Error budget ops

| Remaining budget | Response                                       |
| ---------------- | ---------------------------------------------- |
| > 50%            | Normal velocity (PR + manual sync)             |
| 25–50%           | Cautious; extra review for infra               |
| < 25%            | Freeze non-critical deploys; open freeze issue |
| 0%               | SEV2; reliability sprint                       |

Weekly checklist: [sre/error-budget/weekly-review.md](sre/error-budget/weekly-review.md). Full policy: [error-budget-policy.md](sre/error-budget-policy.md).

## Incident response

Light flow for a single-cluster reference:

1. **Classify:** User-facing (ingress/TLS/uptime), deploy (Argo OutOfSync), policy (Kyverno / Binary Authorization), SLO burn, or paging.
2. **Stop the bleed:** Hold discretionary syncs; revert bad digests before deep debug.
3. **Open the runbook** from the alert documentation URL.
4. **Severity:** [sre/incident-response/severity.md](sre/incident-response/severity.md).
5. **Evidence:** Argo sync history, GitHub Actions run, Monitoring charts, Kyverno / Binary Authorization events.

On-call notes: [sre/oncall/](sre/oncall/README.md).

## Game day honesty

| Scenario        | Status                                                                           |
| --------------- | -------------------------------------------------------------------------------- |
| 03 Redis / cart | **Executed** (2026-07-04); PagerDuty acknowledge and alert path **not** verified |
| 01, 02, 04      | Deferred until a live rebuild — not part of closed-path claims                   |

Status table: [sre/game-days/reports/STATUS.md](sre/game-days/reports/STATUS.md). Postmortem: [2026-07-04-redis-cart-down.md](sre/postmortems/2026-07-04-redis-cart-down.md).

## Disaster recovery / rebuild

**After teardown:** Recovery means **rebuild from Git**, not failover to a warm standby.

| Need                       | Entry                                             |
| -------------------------- | ------------------------------------------------- |
| Stand up GCP + cluster     | [setup 01–16](guides/setup/README.md)             |
| Redis / cart restore notes | [redis-restore.md](runbooks/redis-restore.md)     |
| Cluster rebuild notes      | [cluster-rebuild.md](runbooks/cluster-rebuild.md) |
| Tear down again            | [teardown.md](runbooks/teardown.md)               |

Terraform may include optional `enable_monitoring_iac` / `enable_backup_iac` flags (default **false**). Those modules are **not** part of the closed-path proof. Lived uptime and paging used the Topics 13–14 scripts and console path.

This reference does **not** claim formal multi-region RTO/RPO numbers.

## Cadence (when live)

| Cadence         | Task                                                                                                                                                      |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Weekly          | Error-budget review; orphan scan if the project is live ([weekly-review](sre/error-budget/weekly-review.md) · `scripts/teardown/orphan-resource-scan.sh`) |
| On digest merge | Manual Argo sync                                                                                                                                          |
| Monthly         | Kyverno reports; failed admissions                                                                                                                        |
| As needed       | Capacity notes in [sre/capacity/baseline.md](sre/capacity/baseline.md)                                                                                    |

## Runbooks index

| Runbook                                                      | One-line                |
| ------------------------------------------------------------ | ----------------------- |
| [`runbooks/README.md`](runbooks/README.md)                   | Index                   |
| Availability / uptime / deploy / Redis                       | Alert-linked procedures |
| [`runbooks/teardown.md`](runbooks/teardown.md)               | Ordered destroy         |
| [`runbooks/cluster-rebuild.md`](runbooks/cluster-rebuild.md) | Rebuild pointer         |

Do not copy full runbook steps into this page.
