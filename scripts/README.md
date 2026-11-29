# Scripts

Operational helpers — **not** replacements for `docs/guides/setup/` guides.

## Layout

- `bootstrap/` — prerequisite validation
- `game-days/` — failure injection (Phase 7)
- `teardown/` — pre-destroy and orphan scans (Phase 8)
- `load/` — light browse smoke for capacity / SLO signal
- `media/` — regenerate operational PNG screenshots

## Media generation

| Script                                | Purpose                                                   |
| ------------------------------------- | --------------------------------------------------------- |
| `media/generate-media-screenshots.py` | SLO dashboard, runbook lint, PagerDuty test incident PNGs |

## Observability / alerting (Phase 6–7)

| Script                                  | Purpose                                                            | Setup guide                                                               |
| --------------------------------------- | ------------------------------------------------------------------ | ------------------------------------------------------------------------- |
| `attach-pagerduty-channel.sh`           | Attach PagerDuty notification channel to all alert policies        | [14-pagerduty.md](../docs/guides/setup/14-pagerduty.md) step 4            |
| `create-uptime-check.sh`                | Create storefront uptime check and alert policy                    | [13-observability-slos.md](../docs/guides/setup/13-observability-slos.md) |
| `create-argocd-uptime-check.sh`         | Create Argo CD uptime check (design intent)                        | —                                                                         |
| `create-burn-rate-policies.sh`          | Create availability SLO burn-rate alert policies                   | [13-observability-slos.md](../docs/guides/setup/13-observability-slos.md) |
| `create-latency-burn-rate-policies.sh`  | Create latency SLO burn-rate policies (design intent)              | —                                                                         |
| `create-supplemental-alert-policies.sh` | Create bad-deploy and redis-cart alert policies                    | [13-observability-slos.md](../docs/guides/setup/13-observability-slos.md) |
| `validate-runbook-links.sh`             | Lint alert policy ↔ runbook registry consistency                   | `make runbook-lint`                                                       |
| `lib/runbooks.sh`                       | Resolve runbook URLs from `observability/monitoring/runbooks.yaml` | —                                                                         |
| `attach-argocd-armor.sh`                | Attach Cloud Armor `argocd-edge` to Argo CD ingress backend        | [security.md](../docs/security.md)                                        |
