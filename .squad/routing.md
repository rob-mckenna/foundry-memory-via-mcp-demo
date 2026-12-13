# Work Routing

## Routing Table

| Work Type | Route To | Concrete ownership |
|-----------|----------|--------------------|
| Platform support, API versions, auth contract, region, G0 verdict | architect | New Foundry Basic setup, Functions remote MCP, verified West US 3 model/quota and blocker resolution |
| Infrastructure, identities, budgets, teardown | terraform | Minimal Terraform, provider registration, Cosmos data RBAC, Function Storage and resource-group cleanup |
| Memory tools and server enforcement | mcp | Authenticated phase/run/case permissions, Cosmos CRUD, ETags, idempotency, reconciliation, history and controlled procedures |
| Agent definitions, synthetic data and playground | agent-demo | Three Prompt Agents, scoped connections, fixtures, idempotent deployment, seed/reset and playground runbook |
| Gates, traces, negative cases and held-out evaluation | tester | G1-G5 evidence, fresh conversations, authorization denial, conflicts, deterministic evaluation and reset rehearsal |
| Accepted durable decisions | Scribe | Merge accepted decisions through the configured state backend; no session/log manufacture |
| Ready work and blocker monitoring | Ralph | Monitor gates and owner handoffs without starting blocked downstream implementation |
| Synthetic-only and administrative-only safety review | Rai | Reject PHI, unsupported clinical claims, agent approval tools and unsafe procedure activation |
| Support and outcome claim review | Fact Checker | Verify official sources and distinguish documentation, live reads and executed connectivity |

## Issue Routing

| Label | Action | Who |
|-------|--------|-----|
| `squad` | Triage and route within the confirmed scope | architect |
| `squad:{name}` | Handle the bounded assignment for that registered member | Named member |

## Rules

1. The coordinator dispatches only explicitly authorized scope. This initialization stops at G0; no speculative G1-G5 work.
2. Architect owns the G0 verdict. Documentary support is not authenticated playground connectivity.
3. Keep West US 3; never silently switch region, model SKU or security requirements to bypass a blocker.
4. Use one new Foundry project, public authenticated Functions MCP and application Cosmos memory. Preserve the other track.
5. All mutable decisions, histories, identity, audit and memory use governed state tools; never filesystem state writes or manual state commits.
6. Route durable decision merging to Scribe only when accepted decisions exist. Do not create logging/session files.
7. Review rejection requires a different revision owner if the reviewer applies lockout; the coordinator enforces it.
8. Do not store personal user information, credentials or real PHI. Approval remains a trusted administrative operation, never an agent tool.
