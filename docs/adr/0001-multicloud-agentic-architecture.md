# ADR-0001: Multi-Cloud Agentic Platform Topology & Protocol Standards

* **Status:** Accepted
* **Date:** 2026-12-05

## Context
Enterprise agentic AI systems rarely live inside a single cloud boundary. Data resides across Google Cloud (BigQuery, Cloud Storage), AWS (S3, operational APIs), and Azure (Entra-protected enterprise apps), while security teams require strict tenant isolation, verifiable agent identity, and prompt/response inspection.

## Decision
1. **Primary Orchestration Plane on Google Cloud:** Build core single-agent and multi-agent workflows (sequential, parallel, coordinator, review/critique, and human-in-the-loop patterns) using **Agent Development Kit (ADK)** deployed to **Cloud Run** / **Agent Runtime**.
2. **Standardized Tooling via MCP:** Expose domain tools and cross-cloud data connectors as **Model Context Protocol (MCP)** servers over streamable HTTP—separating **local tenant-scoped MCP servers** (strict IAM/VPC-SC isolation) from **shared global MCP servers** (private connectivity + end-user identity propagation).
3. **Cross-Cloud Agent Interoperability via A2A:** Use **Agent-to-Agent (A2A)** contracts (`packages/schemas/`) for delegating tasks between GCP ADK agents and peer agents on AWS/Azure.
4. **Defense-in-Depth Governance:** Enforce **Model Armor** (prompt injection & PII scrubbing), **Principal Access Boundaries (PAB)**, **VPC Service Controls**, and **Agent Registry** identity verification.

## Consequences
* **Positive:** Decouples agent reasoning from underlying cloud storage; enables zero-copy cross-cloud analytics; keeps each cloud stack independently deployable via isolated Terraform state keys.
* **Trade-offs:** Requires disciplined schema versioning in `packages/schemas/` and explicit identity propagation across MCP/A2A hops.
