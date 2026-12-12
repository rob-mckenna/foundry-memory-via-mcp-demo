# GitHub Squad kickoff — Bare-bones

Read `SQUAD_BOOTSTRAP_BARE_BONES.md` fully. This is the minimal public-endpoint track, separate from the other track. Initialize Squad with architect, Terraform, MCP/backend, agent/demo, and test owners. Target Monday, December 14, 2026.

First complete Gate 0: verify latest **new Microsoft Foundry** resource/project, Prompt Agent playground and MCP compatibility, authentication, model/region quota and required dependencies. Verify Azure Functions remote MCP integration. Record exact supported APIs, decisions and blockers. Do not use classic Foundry/hubs or native Memory Store.

Then implement one Foundry project and three Prompt Agents (`pa-memory-phase1`, `pa-memory-phase2`, `pa-memory-phase3`) using one authenticated Azure Functions MCP endpoint and one Cosmos DB account, with no private networking or Search. All application memory must flow through MCP to Cosmos DB. Foundry platform state is separate. Use only synthetic prior authorization cases.

Deliver Essential explicit persistence, Intelligent automatic extraction and validated reconciliation, and Adaptive procedure proposal, held-out evaluation, trusted admin approval and approved reuse. Enforce phase tool permissions, provenance and versioning in MCP code, not only agent instructions. Approval is never an agent tool.

Execute G0 platform validation -> G1 end-to-end connectivity -> G2 Essential -> G3 Intelligent -> G4 Adaptive -> G5 playground rehearsal. Include Terraform, repeatable seed/reset, negative tests, actual tool traces, expected playground prompts, costs and cleanup. Mark each gate PASS/FAIL/NOT TESTED with evidence. Do not stop after planning, relax required security, or claim untested results. Start now with Gate 0 and scaffolding.
