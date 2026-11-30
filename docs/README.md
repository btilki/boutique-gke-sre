# Documentation — boutique-gke-sre

This folder describes what the closed reference built and how to rebuild it. For controls and non-claims, start with [`security.md`](security.md).

If this index disagrees with [`guides/setup/`](guides/setup/README.md) on bootstrap steps, the setup guide wins.

## Where to start

| I want to…                  | Read                                                                                                                                                                 |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Skim                        | [`../README.md`](../README.md) → [`architecture.md`](architecture.md) → [`operations.md`](operations.md)                                                             |
| Design / reliability review | [`operations.md`](operations.md) · [`security.md`](security.md) · [`evidence/`](evidence/README.md)                                                                  |
| Rebuild                     | [`guides/getting-started.md`](guides/getting-started.md) · [`guides/setup/`](guides/setup/README.md) (Topics 01–16) · [`runbooks/teardown.md`](runbooks/teardown.md) |

## Pillars and guides

| Doc                                                              | Job                                    |
| ---------------------------------------------------------------- | -------------------------------------- |
| [`architecture.md`](architecture.md)                             | System map                             |
| [`security.md`](security.md)                                     | Controls + non-claims                  |
| [`operations.md`](operations.md)                                 | Day-2 SRE ops                          |
| [`guides/getting-started.md`](guides/getting-started.md)         | Rebuild overview                       |
| [`guides/deployment.md`](guides/deployment.md)                   | Digest promote + manual sync           |
| [`guides/implementation-plan.md`](guides/implementation-plan.md) | Slim phase map (01–16)                 |
| [`guides/setup/`](guides/setup/README.md)                        | Rebuild ledger                         |
| [`runbooks/`](runbooks/README.md)                                | Alert procedures                       |
| [`adr/`](adr/README.md)                                          | Decisions                              |
| [`sre/`](sre/README.md)                                          | SLOs, game days, error budget, on-call |
| [`evidence/`](evidence/README.md)                                | Proof screenshots (history)            |

Sister platforms: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops)
