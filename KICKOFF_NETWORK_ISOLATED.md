# GitHub Squad Kickoff — Network-Isolated, P0/P1 First

Read `SQUAD_BOOTSTRAP_NETWORK_ISOLATED.md` in full. Its mandatory execution gates override any general parallelization instructions.

**Target: Monday, December 14, 2026.**

## Preserve the existing Squad

The Squad team has already been initialized.

- Preserve existing agents, personas, assignments history, and accumulated project context.
- Do not recreate or recast the team unless a specific P0/P1 capability gap requires it.
- Review current assignments, in-flight work, branches, and blockers.
- Pause all P2/P3 implementation and reassign available capacity to P0/P1.
- Parallelize independent work within P0/P1 only.

Before execution, report the existing roster, revised assignments, paused work, blockers, and current gate status. Then proceed without requiring another kickoff.

## Mandatory priorities

**P0 — Network-isolated infrastructure and connectivity**

- Validate Azure governance policies and current Microsoft Foundry capabilities.
- Deploy policy-compliant Terraform infrastructure, including private networking, Bastion/jumpbox, Foundry, private MCP, and Cosmos DB.
- Prove an authenticated Foundry Prompt Agent → private MCP → Cosmos DB read/write operation.
- Capture actual test evidence.

**P1 — Essential Memory**

- Configure `pa-memory-phase1`.
- Seed synthetic prior authorization case PA-1042.
- Save case memory through MCP.
- Start a new Foundry playground conversation.
- Retrieve the persisted memory through MCP.
- Verify Cosmos DB records and MCP tool traces.
- Reset and repeat successfully.

## Hard stop/go requirement

**Do not begin, delegate, scaffold, deploy, configure, or test P2 Intelligent Memory or P3 Adaptive Memory until P1 has passed end-to-end testing.**

- Record G0, G1, and G2 as PASS with supporting evidence in `docs/VALIDATION.md`.
- The Squad lead must explicitly authorize proceeding after G2 PASS.
- If P0 or P1 fails, focus engineering effort on resolving the blocker.
- Do not weaken network isolation or bypass governance policies.
- Do not provision optional Azure AI Search hybrid indexing, embeddings, or additional phase agents before G2 PASS.

After G2 PASS, implement and validate P2. Begin P3 only after G3 PASS.

## Delivery expectations

Use the latest Microsoft Foundry project architecture and Prompt Agents only. No classic Foundry, hubs, Hosted Agents, or native Foundry Memory Store.

All application memory must use MCP and Cosmos DB. Foundry platform state remains separate.

Deliver Terraform, reproducible seed/reset scripts, playground prompts, actual tool traces, validation results, a minimal runbook, and cleanup instructions.

**Success by Monday means P0 and P1 work end-to-end. P2 and P3 are stretch goals.**

Start with the existing Squad, review assignments, and execute G0 and P0/P1. Do not stop after planning.
