# Enterprise Multi-Cloud Agentic Platform

Reference architecture, infrastructure-as-code, and production-grade agentic AI services spanning **Google Cloud (GCP)**, **Amazon Web Services (AWS)**, and **Microsoft Azure**. Built to demonstrate multi-agent orchestration (ADK), Model Context Protocol (MCP) tool servers, Agent-to-Agent (A2A) interoperability, and zero-trust enterprise governance.

---

## Architecture Overview

```text
+-----------------------------------------------------------------------------------+
|                        Zero-Trust Perimeter & Control Plane                       |
|   IAP / Cloud Armor / Model Armor  |  VPC Service Controls & PAB  |  Agent Reg.   |
+-----------------------------------------------------------------------------------+
         |                                  |                                |
         v                                  v                                v
+-------------------------+    +-------------------------+    +---------------------+
|   Google Cloud (Primary)|    |      AWS (Tools/MCP)    |    |   Azure (A2A Peer)  |
| - Agent Runtime & ADK   |    | - Bedrock / ECS / Lambda|    | - AI Foundry / ACA  |
| - Cloud Run & BigQuery  |    | - S3 / MCP Gateways     |    | - Entra ID / RBAC   |
| - Managed MCP Servers   |    | - Dev Workstation (EC2) |    | - Cross-Cloud Tools |
+-------------------------+    +-------------------------+    +---------------------+
```

---

## Repository Structure

```text
enterprise-multicloud-agentic-platform/
├── README.md                          # Architecture overview, multi-cloud matrix, quickstart
├── docs/
│   ├── adr/                           # Architecture Decision Records (ADRs)
│   └── runbooks/                      # Deployment, credit/cost guardrails, incident & rollback guides
├── infra/
│   ├── dev-box/                       # Tailscale-secured Ubuntu workstation + S3 state bucket + auto-stop
│   ├── gcp/                           # Cloud Run, Agent Runtime, IAM/PAB, Model Armor, VPC/PSC
│   ├── aws/                           # Bedrock/Lambda/ECS, IAM, MCP gateways, VPC endpoints
│   └── azure/                         # AI Foundry/container hosting, Entra ID/RBAC, networking
├── packages/
│   ├── schemas/                       # Shared A2A payloads, tool contracts, structured I/O models
│   └── common-eval/                   # Reusable eval datasets, autorater/metric helpers, safety checks
├── services/
│   ├── gcp-adk-agents/                # Primary GCP ADK single/multi-agent workflows & A2A endpoints
│   ├── mcp-servers/                   # Standardized MCP tool servers (data, APIs, cross-cloud connectors)
│   └── multicloud-orchestrator/       # Cross-cloud coordination, routing & federated RAG-analytics
└── .github/
    └── workflows/                     # CI: lint, unit/eval tests, Terraform fmt/validate
```

---

## Multi-Cloud Capability Matrix

| Capability | Google Cloud (Primary Plane) | AWS (Workstation & Tool Plane) | Azure (Federated Peer Plane) |
| :--- | :--- | :--- | :--- |
| **Agent Orchestration** | Agent Development Kit (ADK), Agent Runtime | Strands / Bedrock Agents / Lambda | Microsoft Agent Framework / AI Foundry |
| **Tool & Agent Protocols** | Managed & Self-Hosted MCP, A2A | MCP Tool Servers (Streamable HTTP) | MCP & A2A Cross-Cloud Endpoints |
| **Data & Grounding** | BigQuery, AlloyDB, Cloud Storage, Knowledge Catalog | Amazon S3 (Zero-copy / federated reads) | Azure AI Search / Blob Storage |
| **Security & Identity** | IAM, Principal Access Boundaries (PAB), VPC-SC, Model Armor | IAM Roles, IMDSv2, Outbound-only SGs, Tailscale | Entra ID, Managed Identities, RBAC |
| **IaC & State** | Terraform (`portfolio/gcp-agent-plane/terraform.tfstate`) | Terraform (`dev-box/terraform.tfstate`, `portfolio/aws-mcp/...`) | Terraform (`portfolio/azure-a2a-peer/...`) |

---

## Quickstart

1. **Bootstrap the Cloud Workstation & Shared Remote State (`infra/dev-box/`):**
   ```bash
   cd infra/dev-box
   cp terraform.tfvars.example terraform.tfvars
   # Populate tailscale_auth_key and code_server_password in terraform.tfvars
   terraform init
   terraform apply
   ```
2. **Migrate Terraform State to S3:**
   Copy the `terraform_state_bucket_name` output (`gaa-mc-agentic-tfstate-eu2-*`), uncomment the `backend "s3"` block in `infra/dev-box/backend.tf`, and run:
   ```bash
   terraform init -migrate-state
   ```
3. **Verify Tooling on the Workstation:**
   Connect over Tailscale via `code-server` (`http://<tailscale-ip>:8080`) or SSH (`ssh ubuntu@<tailscale-ip>`) and confirm `terraform`, `uv`, `agy`, `gcloud`, `aws`, and `az` are available.
