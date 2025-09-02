# Azure + HCP Terraform — tfsec-only, Conditional Apply, PR Comment on No-Op

This repo provides a clean, pinned GitHub Actions setup for **Terraform via HCP Terraform**, with:
- **tfsec** scanning on **plan** workflows (PRs), results uploaded to **GitHub Code Scanning**.
- **Conditional apply**: every apply job plans first and **skips apply** when there are **no changes**.
- **PR comment** on no-op applies (dev and tfvars apply) for reviewer clarity.
- A minimal **Azure** example (Resource Group + Storage Account) using env-driven names/tags.

## Setup

1. **HCP Terraform**
   - Create workspaces: `dev`, `stage`, `prod`. These hold Terraform state (no backend block here).
   - (Optional) Use **Variable Sets** for Azure credentials and shared variables.

2. **GitHub Secrets** (Repo → Settings → Secrets and variables → Actions)
   - `TFC_TOKEN`: HCP Terraform API token (required)
   - `TFC_HOSTNAME`: If not set, defaults to `app.terraform.io`

3. **Branch Protections (recommended)**
   - `main`, `release/stage`, `release/prod`: require PR review and passing checks.

4. **Azure**: Update `env/*.auto.tfvars` per environment (location, tags, unique suffix).

## Workflows

- **dev-plan.yml** — PRs to `main` (changes in `terraform/**/*.tf`): tfsec + speculative plan in `dev`.
- **dev-apply.yml** — push to `main` (same paths): plan → **conditional apply** (skip on no changes; PR comment best-effort).
- **tfvars-plan.yml** — PRs changing `env/*.auto.tfvars`: tfsec + speculative plans (matrix: `dev`, `stage`, `prod`).
- **tfvars-apply.yml** — push to `main` (same paths): plan → **conditional apply** (matrix; PR comment best-effort).
- **stage-plan.yml** — PRs to `release/stage`: tfsec + speculative plan in `stage`.
- **stage-apply.yml** — manual dispatch: plan → **conditional apply** to `stage` (protect with Environment approvals).
- **prod-plan.yml** — PRs to `release/prod`: tfsec + speculative plan in `prod`.
- **prod-apply.yml** — manual dispatch: plan → **conditional apply** to `prod` (protect with Environment approvals).

## Terraform Example (Azure)

- **Resource Group**: `example-<env>-rg` (e.g., `example-dev-rg`)
- **Storage Account**: `example<env><unique_suffix>` (≤24 chars, lowercase/digits)
- Env values come from `env/dev|stage|prod.auto.tfvars`:
  - `environment`, `location`, `name_prefix`, `unique_suffix`, `tags`

> Tip: Ensure `unique_suffix` differs per environment (Azure storage account names must be globally unique).

## Pinned Actions

- `actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683`
- `github/codeql-action/upload-sarif@51f77329afa6477de8c49fc9c7046c15b9a4e79d`
- `hashicorp/tfc-workflows-github@8e08d1ba957673f5fbf971a22b3219639dc45661`
- `actions/github-script@60a0d83039c74a4aee543508d2ffcb1c3799cdea`

## .gitignore

Included to keep state files, local overrides, and secrets out of the repo.

---