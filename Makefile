# boutique-gke-sre — common operational targets
# Phase 1: validate, lint, terraform fmt/plan

.PHONY: help validate lint docs-check fmt tf-init tf-plan tf-fmt kyverno-test kubeconform-test boutique-kyverno-test digest-only-test install-hooks runbook-lint orphan-scan-help

TF_ENV ?= terraform/environments/boutique

help:
	@echo "Targets:"
	@echo "  make validate     - Run pre-commit and terraform validate"
	@echo "  make lint         - Run pre-commit hooks on all files"
	@echo "  make docs-check   - Verify docs tree (pillars, guides, setup 01–16, runbooks)"
	@echo "  make fmt          - Format Terraform and YAML"
	@echo "  make tf-init      - terraform init in $(TF_ENV)"
	@echo "  make tf-plan      - terraform plan in $(TF_ENV)"
	@echo "  make kyverno-test         - Run Kyverno policy tests (requires kyverno CLI)"
	@echo "  make boutique-kyverno-test - Apply policies to rendered Boutique chart"
	@echo "  make digest-only-test     - Fail if values-images.yaml uses floating tags"
	@echo "  make runbook-lint         - Validate alert policy ↔ runbook links"
	@echo "  make orphan-scan-help     - Print orphan scan cadence (live gcloud required to scan)"
	@echo "  make install-hooks - Install pre-commit hooks (needs pre-commit + terraform-docs)"

install-hooks:
	@command -v pre-commit >/dev/null || { echo "Install pre-commit: pip install pre-commit"; exit 1; }
	@command -v terraform-docs >/dev/null || { echo "Install terraform-docs: brew install terraform-docs"; exit 1; }
	pre-commit install

validate: lint docs-check runbook-lint
	@echo "==> terraform fmt -check"
	terraform fmt -check -recursive terraform/
	@echo "==> terraform init -backend=false (modules)"
	cd $(TF_ENV) && terraform init -backend=false
	@echo "==> terraform validate"
	cd $(TF_ENV) && terraform validate

lint:
	pre-commit run --all-files || true

fmt:
	terraform fmt -recursive terraform/
	pre-commit run terraform_fmt --all-files || true
	pre-commit run prettier --all-files || true

tf-init:
	cd $(TF_ENV) && terraform init

tf-plan:
	cd $(TF_ENV) && terraform plan

tf-fmt:
	terraform fmt -recursive terraform/

kyverno-test:
	@command -v kyverno >/dev/null || { echo "Install kyverno CLI: https://kyverno.io/docs/kyverno-cli/"; exit 1; }
	kyverno test tests/kyverno/

boutique-kyverno-test:
	./tests/manifest/boutique-kyverno.sh

digest-only-test:
	./tests/manifest/digest-only.sh

kubeconform-test:
	./tests/manifest/kubeconform.sh

runbook-lint:
	./scripts/validate-runbook-links.sh

docs-check:
	@echo "==> root + pillars"
	@test -f README.md
	@test -f LICENSE
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@echo "==> guides"
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@test -f docs/guides/setup/01-gcp-project-apis.md
	@test -f docs/guides/setup/02-terraform-remote-state.md
	@test -f docs/guides/setup/03-vpc-nat.md
	@test -f docs/guides/setup/04-gke-cluster.md
	@test -f docs/guides/setup/05-cloud-dns.md
	@test -f docs/guides/setup/06-ingress-tls.md
	@test -f docs/guides/setup/07-github-wif.md
	@test -f docs/guides/setup/08-artifact-registry-binary-auth.md
	@test -f docs/guides/setup/09-argocd-bootstrap.md
	@test -f docs/guides/setup/10-external-secrets.md
	@test -f docs/guides/setup/11-kyverno-policies.md
	@test -f docs/guides/setup/12-boutique-deploy.md
	@test -f docs/guides/setup/13-observability-slos.md
	@test -f docs/guides/setup/14-pagerduty.md
	@test -f docs/guides/setup/15-cloud-armor.md
	@test -f docs/guides/setup/16-smoke-validation.md
	@test ! -e docs/guides/setup/17-latency-slos-dashboards.md
	@test ! -e docs/guides/setup/18-sre-operability-game-days.md
	@test ! -e docs/guides/setup/19-monitoring-backup-terraform.md
	@test ! -e docs/guides/setup/20-sre-practices-capacity-toil.md
	@test ! -e docs/setup
	@test ! -d docs/architecture
	@test ! -d docs/security
	@test ! -d docs/operations
	@test ! -d docs/release
	@test ! -d docs/troubleshooting
	@test ! -d docs/implementation
	@test ! -d docs/sre/runbooks
	@echo "==> ADRs + runbooks"
	@test -f docs/adr/001-single-cluster.md
	@test -f docs/adr/002-wif-over-sa-keys.md
	@test -f docs/adr/003-manual-argocd-sync.md
	@test -f docs/runbooks/README.md
	@test -f docs/runbooks/browse-availability-burn.md
	@test -f docs/runbooks/checkout-availability-burn.md
	@test -f docs/runbooks/teardown.md
	@echo "docs-check: OK"

orphan-scan-help:
	@echo "Cadence: docs/operations.md"
	@echo "Live scan (requires gcloud + PROJECT_ID):"
	@echo "  export PROJECT_ID=boutique-gke && ./scripts/teardown/orphan-resource-scan.sh"
