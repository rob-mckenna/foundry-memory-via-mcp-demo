# SQUAD_BOOTSTRAP_BARE_BONES.md

## Objective
By Monday, December 14, 2026, build a synthetic Optum Rx prior authorization demo of Essential, Intelligent and Adaptive Memory as a **temporary workaround** for unavailable native Microsoft Foundry Memory Store. All application memory operations go through MCP to Cosmos DB. No native Memory Store APIs, classic Foundry, Foundry hubs, Hosted Agents, or custom chat UI. Demonstrate in the **new Foundry Prompt Agent playground**.

## Minimal architecture
- One current Microsoft Foundry resource/project and supported model deployment, with three separate Prompt Agents: `pa-memory-phase1`, `pa-memory-phase2`, `pa-memory-phase3`.
- One authenticated remote MCP server in Azure Functions (public HTTPS), one Cosmos DB for NoSQL account and application database (`case_memories`, `memory_history`, `procedures`), and required Function Storage. Use managed identity and Cosmos DB data-plane RBAC.
- Terraform provisions Azure infrastructure; supported SDK/API scripts can create/version agent definitions where Terraform does not support them. Include any *required* current Foundry platform dependencies, but keep Foundry conversation/state storage separate from application memory.
- No VNet/private endpoints, Bastion, jumpbox, Azure AI Search, Container Apps, Kubernetes, OCR, or custom UI. Public MCP must still authenticate requests; secrets never go into prompts or Git.
- Confirm latest new Foundry Prompt Agent + Azure Functions MCP support, model/region/quota, tool authentication, and resource APIs **before** implementation. Record unresolved constraints; never assume an unsupported path works.

## Agents and tools
1. **Essential — `pa-memory-phase1`**: `get_memory`, `save_memory`. Save only when explicitly asked; retrieve by case ID in a new conversation. Do not claim success until MCP confirms.
2. **Intelligent — `pa-memory-phase2`**: Phase 1 plus `reconcile_memory`, `get_case_history`. Retrieve current state; automatically identify durable changes in new synthetic evidence even without explicit save request; propose supported updates with provenance; MCP decides whether to commit.
3. **Adaptive — `pa-memory-phase3`**: Phase 2 plus `get_procedures`, `propose_procedure`, and `get_historical_outcomes` if necessary. Derive a candidate administrative checklist from past outcomes, propose it, and later retrieve/use only an approved version. Approval must be a separate trusted admin script, never an agent tool.

## MCP validation (server-side, not just prompts)
- Authenticate caller and enforce phase-specific tool allowlists and `demoRunId`/`caseId` scopes. If the MCP connection cannot distinguish agents, use separate verifiable scoped connections/routes; never trust a caller-supplied agent name.
- Validate keys, types, status values, payload limits, case IDs, source IDs and evidence against seeded synthetic fixtures. Never treat missing evidence as evidence that a clinical event did not occur.
- Use expected version/ETag, idempotency and audit history. Return structured `CREATE`, `NO_CHANGE`, `SUPERSEDE`, `REVIEW_REQUIRED`, `CONFLICT`, or `REJECT`.
- Same fact/source -> `NO_CHANGE`; new supported fact -> `CREATE`; later verified evidence -> `SUPERSEDE` and preserve prior version; ambiguous/contradictory -> `REVIEW_REQUIRED` without overwriting; stale version -> `CONFLICT`; unauthorized/invalid -> `REJECT`.
- Proposals must include steps, supporting case IDs, rationale and version. Evaluate against held-out synthetic cases with deterministic evidence-gap/follow-up measures. Trusted admin approval only; proposed/retired procedures must never be applied.
- Cosmos DB is authoritative; all application memory, history and procedure reads/writes flow through MCP. No real PHI, real payer criteria, clinical decisions or claims of automatic native-memory migration.

## Synthetic fixtures and playground prompts
- `PA-1042`: missing prior medication-trial and lab documentation. `DOC-PA1042-02`: prior medication trial now documented; lab remains missing.
- `PA-1001`, `PA-1002`, `PA-1003`: synthetic historical administrative cases/outcomes. `PA-1050`: held-out new case for procedure reuse. Use `demoRunId` for reset isolation.

**Phase 1**
1. `For synthetic case PA-1042, remember that prior medication-trial and lab documentation are outstanding. Save the review status as awaiting documentation.`
2. **New conversation:** `Retrieve the stored memory for PA-1042. What is outstanding?`

**Phase 2**
1. `Provider update DOC-PA1042-02 for PA-1042: the medication trial is now documented, but the lab result remains missing. What changed?`
2. `Show the current and previous PA-1042 memory values and the source of each change.`

**Phase 3**
1. `Review outcomes for PA-1001, PA-1002 and PA-1003 and propose an improved administrative evidence-review checklist. Do not activate it.`
2. **Admin script:** evaluate on a held-out fixture, then approve the valid proposed version.
3. **New conversation:** `Apply the currently approved administrative review procedure to PA-1050. Show the procedure ID/version and remaining evidence gaps.`

## Squad work and acceptance gates
- **Architect:** verify current new Foundry and MCP integration, authentication, region, quota and dependencies.
- **Terraform engineer:** minimal infrastructure, identity, cost and teardown.
- **MCP engineer:** Functions tools, Cosmos CRUD, reconciliation, history and controlled procedures.
- **Agent/demo engineer:** three checked-in instruction/tool manifests, idempotent agent deployment, synthetic fixtures, seed/reset and playground runbook.
- **Tester:** tool traces, version conflicts, scope/authorization denial, deterministic procedure evaluation and fresh-conversation tests.

G0. Confirm current support and document official sources/decisions.  
G1. Terraform deployment; authenticated playground -> MCP -> Cosmos DB read/write succeeds.  
G2. Phase 1 recall in a new conversation, verified in Cosmos DB.  
G3. Phase 2 automatic extraction, versioned reconciliation, source and ambiguity tests.  
G4. Phase 3 proposed procedure, held-out evaluation, admin approval, approved reuse on PA-1050.  
G5. Reproducible reset, full playground rehearsal, logs and cleanup.

Record each gate as PASS/FAIL/NOT TESTED with evidence in `docs/VALIDATION.md`. Prioritize G0-G2 first; never claim untested phases work.

## Repository deliverables
`infra/`, `app/mcp/` (memory, reconciliation, procedures), `agent/` (three instructions/tool manifests and deployment), `data/` (synthetic fixtures), `scripts/` (seed, reset, approve, teardown), `tests/`, `demo/PROMPTS.md`, `demo/RUNBOOK.md`, `docs/DECISIONS.md`, `docs/VALIDATION.md`, and `README.md` with costs and limitations.

Documentation starting points:
- https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/prompt-agents
- https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/model-context-protocol
- https://learn.microsoft.com/en-us/azure/azure-functions/functions-mcp-foundry-tools
