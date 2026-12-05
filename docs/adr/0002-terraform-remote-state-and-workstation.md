# ADR-0002: Shared S3 Remote State & Portable Thin-Client Workstation

* **Status:** Accepted
* **Date:** 2026-12-05

## Context
Development is executed from an iPad Pro thin client connected to a cloud workstation (`infra/dev-box/`), while Terraform manages infrastructure across AWS, GCP, and Azure. Local state on an ephemeral workstation risks state loss or accidental Git commits.

## Decision
1. **Shared Remote State Bucket:** Store all portfolio Terraform state files in a versioned, SSE-AES256 encrypted, public-access-blocked S3 bucket (`gaa-mc-agentic-tfstate-eu2-*`) using Terraform's native S3 lockfile (`use_lockfile = true`).
2. **Stack-Level State Isolation:** Separate state keys per stack (`dev-box/terraform.tfstate`, `portfolio/gcp-agent-plane/terraform.tfstate`, `portfolio/aws-mcp/terraform.tfstate`, `portfolio/azure-a2a-peer/terraform.tfstate`).
3. **Portable Workstation Bootstrap:** Keep OS package and CLI installation (`code-server`, `tmux`, Tailscale, Docker, Terraform, `uv`, `agy`, `gcloud`, `aws`, `az`) inside `infra/dev-box/cloud-init.yaml` so the workstation can run on AWS EC2 (`t4g.medium`) today or migrate cleanly to Google Compute Engine in the future.

## Consequences
* **Positive:** Zero DynamoDB lock table overhead; sub-penny monthly state storage cost; clean migration path between AWS EC2 and GCP Compute Engine.
* **Trade-offs:** Requires a two-step bootstrap (`terraform apply` locally -> `terraform init -migrate-state`) when creating the state bucket for the first time.
