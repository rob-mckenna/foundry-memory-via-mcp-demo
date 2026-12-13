# SQUAD_BOOTSTRAP_NETWORK_ISOLATED.md

## Mission
**Track:** Network-isolated workaround. All application memory must use MCP and Cosmos DB, not native Foundry Memory Store. Foundry platform state is separate; migration later is not guaranteed. This track is independent of the bare-bones track.

Build **optumrx-pa-memory-demo**, a customer-neutral, synthetic Optum Rx-style prior authorization (PA) memory demonstration for **Monday, December 14, 2026**. Use GitHub Squad to coordinate implementation. Deliver three progressive phases using **three independently configured Microsoft Foundry Prompt Agents in one Foundry project** tested in the **new Foundry agent playground**. Infrastructure must be Terraform-managed, private-networked, and accessible from a no-public-IP jumpbox via Azure Bastion.

This is a technical demonstration, not a production clinical or coverage decision system. Use only synthetic patient/provider information and simulated review outcomes. Never claim the demo is an actual Optum Rx application or a UHG-approved architecture.

## Hard constraints
1. Use the **current Microsoft Foundry resource and Foundry project** (`Microsoft.CognitiveServices/accounts` with Foundry configuration and `accounts/projects`), not classic Foundry, hub-based projects, Azure ML workspaces, or classic Agent Service samples.
2. **Prompt Agents only**. No Hosted Agents, custom agent orchestration runtime, LangGraph, Semantic Kernel orchestration, or custom chat frontend.
3. Demonstrate all phases in the **Foundry agent playground** from a browser on the private jumpbox. Create all three agents through supported portal/API/SDK automation and version their separate instructions and tool definitions in Git.
4. Use Terraform for all Azure infrastructure, preferably AzureRM for mature resources and AzAPI for current Foundry control-plane features. Pin provider versions after checking compatibility.
5. Enforce private network access for Foundry, Cosmos DB, Azure AI Search, agent state dependencies, and the tool service. No public IP on jumpbox or MCP workload. Use Azure Bastion for browser access to a Windows jumpbox (or document and validate a Linux desktop alternative).
6. Use **Standard Agent Setup with private networking**, including all required customer-owned storage/state dependencies, role assignments, delegated subnets, capability host, private DNS and private endpoints. Do not assume the Cosmos DB used for custom memory automatically replaces Foundry's required agent-state storage.
7. Prefer one small **private MCP server** (Python FastAPI/MCP or official compatible SDK, hosted on Azure Container Apps internal ingress) exposing explicit memory operations. Confirm current Foundry Prompt Agent support and private MCP networking before implementation. Do not silently substitute a publicly reachable tool endpoint.
8. Use only synthetic data. No real PHI, payer policies, clinical recommendations, coverage approvals, or automated clinical decisions.
9. Provision **one private Azure AI Search service** and one minimal hybrid-search index for synthetic case evidence and approved procedure references. Use keyword + vector retrieval in Phases 2 and 3; Phase 1 must not depend on Search. Do not add OCR, event bus, extra agent runtimes, custom web UI, or Kubernetes unless a verified dependency requires one.
10. No hardcoded secrets or tenant/subscription identifiers. Prefer Entra ID managed identity and RBAC. Do not disable TLS or security to make the demo work.
11. Enforce phase-specific tools and server-side permissions, with independent demo state (`demoRunId`, `caseId`) and repeatable seed/reset scripts. Do not rely on prompt instructions alone for authorization.
12. Document every feature that is preview, region-limited, model-limited, or not yet validated. Do not claim deployment success until tested.

## Architecture

Browser on Windows jumpbox (private VM, no public IP)
  -> Azure Bastion for secure access
  -> new Microsoft Foundry portal and Prompt Agent playground
  -> **one new Foundry project, three Prompt Agents** sharing one model deployment:
     - `pa-memory-phase1`: explicit read/write persistence only
     - `pa-memory-phase2`: persistence + extraction/reconciliation + hybrid evidence retrieval
     - `pa-memory-phase3`: Phase 2 + proposed/approved procedure retrieval and reuse
  -> one project-connected private MCP tool service (internal Azure Container Apps)
  -> managed identity -> Cosmos DB for NoSQL (source of truth for memory, history, procedures)
  -> managed identity -> Azure AI Search (derived, rebuildable index for hybrid retrieval)

The Prompt Agent runtime reaches private tools through its configured Standard Agent Setup delegated VNet subnet. Foundry state storage, Cosmos DB, Azure AI Search, Azure Storage and other required dependencies use their documented private endpoints, DNS zones and RBAC. Validate browser/portal control-plane access separately from private agent data-plane access; Bastion alone does not solve agent egress.

All three agents use the **same project, infrastructure, private MCP service and model deployment**. They have independent versioned instructions and explicit tool allowlists. The MCP service validates agent identity/permissions where supported and enforces phase-specific operations server-side; if caller identity cannot be securely distinguished, use separate per-agent tool connections/credentials or isolated routes and document the verified boundary. Do not treat an agent name supplied in a tool argument as authorization.

Use `demoRunId` plus `caseId` for state isolation. Phase 2/3 may use seeded copies of the same synthetic case to show progression without accidental cross-phase contamination. Use one Terraform environment and no additional agent runtimes.

## Azure AI Search design
- Provision **one Search service** via Terraform, public network access disabled, private endpoint and DNS configured, with least-privilege managed identity access from the MCP service. Confirm tier supports required vector features in target region.
- Create **one small hybrid index** for synthetic case evidence and approved procedure references: `id`, `demoRunId`, `caseId`, `documentType`, `text`, `contentVector`, `sourceId`, `memoryVersion`, `approvalStatus`, `updatedAt`. Use filterable metadata fields and vector dimensions matching the chosen supported embedding model.
- Use keyword + vector queries with mandatory `demoRunId` and case/scope filtering; return source IDs. Do not rely on relevance ranking to authorize access. No semantic ranker required for the MVP.
- Index synthetic evidence and **approved** procedure references only. Cosmos DB remains authoritative for case memory, reconciliation history, procedure approval state, and audit. Treat Search as a derived index; use a deterministic indexer/upsert/reset script and re-check current approval status in Cosmos DB before applying procedures.
- **Phase 1:** Cosmos DB direct retrieval; no Search dependency.
- **Phase 2:** Search retrieves related evidence and potential conflicts, but deterministic validation and Cosmos DB writes perform reconciliation.
- **Phase 3:** Search retrieves similar approved procedure references and example cases; the agent must only apply currently approved procedures verified from Cosmos DB.
- Avoid separate Azure OpenAI resources if a supported Foundry model deployment can generate embeddings; confirm deployment and API support. If embedding availability blocks Monday, implement keyword search as an explicitly labeled degraded mode, not a falsely claimed hybrid-search demonstration.

## Implementation contracts (seven required fixes)

### 1. Infrastructure dependency and identity matrix

Squad must implement and maintain `docs/INFRA_IDENTITY_MATRIX.md` with resource, owner, identity, permission, network path, provisioning order, and validation command. The minimum matrix is:

| Component | Principal / access | Dependency and validation |
| --- | --- | --- |
| Terraform runner | Workload identity or interactive Entra principal; scoped infrastructure rights plus role-assignment rights where needed | Register required providers; create RG, VNet, private DNS, private endpoints, and RBAC. Never commit credentials. |
| Foundry account and project | Provisioning principal plus project managed identity; Foundry roles for operator | Deploy new resource/project, supported model deployment, Standard Agent Setup, **project-level capability host**; verify portal and Responses/agent data plane. |
| Foundry Standard Setup dependencies | Project identity with documented Cosmos DB, Storage, Search, Key Vault permissions | Provision and connect these **before** agents. Validate capability host and agent conversation persistence. |
| MCP service (Container Apps) | Workload managed identity for Cosmos DB data and Search index query/write operations; distinct from agent identity | Internal ingress, private DNS, image registry pull, workload subnet, tool endpoint and authorization tests. |
| Three agent MCP connections | Supported distinct Entra identities/connections or separate credentials mapped server-side to phase allowlists | Validate permitted and denied tool invocations for each agent; no trust in agent-supplied phase string. |
| Azure AI Search | MCP workload identity for search/index operations; provisioning identity for schema management | Private endpoint, index creation, hybrid queries, metadata filters; embedding endpoint accessible privately. |
| Jumpbox and Bastion | Human operator with VM login and least-privilege Foundry access | Bastion connects to VM without public IP; browser reaches Foundry portal and required private data-plane endpoints. |

Minimum Terraform order: network/DNS -> platform dependencies and private endpoints -> Foundry account/project and capability host -> model deployments -> MCP/identity and Search index -> three agent definitions/connections -> seed/validate. Let Terraform dependency graph and explicit dependencies encode ordering; don't rely on arbitrary sleeps.

### 2. Separate Foundry platform state from application memory

- **Foundry Standard Agent Setup:** customer-owned Cosmos DB for threads/messages/agent metadata, Storage for files, Search for platform vector stores, and Key Vault/capability settings as currently required. Let Foundry create/manage its own required databases, containers, indexes, and schemas. Validate current Cosmos DB throughput requirements and quota before deployment.
- **Demo application memory:** use a dedicated Cosmos DB database with `case_memories`, `memory_history`, and `procedures`; never write directly into Foundry-managed state containers. Prefer a separate Cosmos DB account only if required by isolation/policy; otherwise reuse the account with logically separated database and explicit RBAC, acknowledging shared throughput/cost.
- **Demo Search index:** a separately named application index in the same Search service; do not modify Foundry-managed indexes. Cosmos DB is authoritative; Search is a rebuildable projection.
- In `docs/INFRA_IDENTITY_MATRIX.md`, name every actual resource/database/index and identity, record RU/s budget, Search tier, model quota, and permissions. Do not assume the demo memory database fulfills Foundry Standard Setup state requirements.

### 3. Private MCP authentication and enforceable per-agent authorization

- Gate 0 must select a **documented, currently supported** Foundry MCP authentication method. Prefer Entra-backed per-agent connections/identities when the current service actually passes a distinguishable authenticated principal to the MCP server; otherwise use three separate scoped connection credentials or independently authenticated routes. Store credentials in Key Vault, never in source or agent prompts.
- Create per-agent allowlists: Phase 1 `get_case_memory`, `save_case_memory`, `get_memory_audit`; Phase 2 adds `search_case_evidence`, `reconcile_case_memory`; Phase 3 adds `search_approved_procedures`, `get_approved_procedure`, `propose_procedure`. If Phase 2 needs Phase 1 operations, include them explicitly.
- **Approval is never an agent tool.** `approve_procedure` is accessible only to the authenticated admin CLI/fixture. Enforce authorization and `demoRunId`/`caseId` scope in the MCP service and backing queries. Reject forged agent names, cross-run requests, unauthorized tools, and missing/invalid tokens.
- Validate authentication separately from networking: endpoint reachable, unauthenticated request denied, each agent's allowed tool succeeds, each disallowed tool fails, admin-only approval fails from all agents. Record evidence in `docs/VALIDATION.md`.

### 4. Minimal hybrid Search and embedding pipeline

- Indexing flow: deterministic synthetic JSON fixtures -> normalization/chunking (one small record per evidence item/procedure) -> supported embedding model endpoint -> index upsert with stable IDs and filterable `demoRunId`, `caseId`, `documentType`, `approvalStatus`, `sourceId`.
- Query flow: MCP validates caller and scope -> keyword + vector query with mandatory metadata filters -> source IDs/snippets returned -> Cosmos DB verifies current authoritative case state and procedure approval before any use.
- Keep a single index and no indexers, skillsets, semantic ranker, or knowledge bases for MVP. Prefer push indexing from `scripts/index_search.py`. Confirm embedding model name, dimensions, endpoint, quota, network route, and private access before implementation; document any model-specific restrictions.
- `scripts/index_search.py --reset --run-id <id>` must rebuild that run's synthetic index entries idempotently. Handle replays, stale vectors, deleted/superseded memories, and approval status changes; avoid treating Search as authoritative.
- Tests must prove keyword-only and vector-only contributions to hybrid results, source attribution, case/run filtering, and no retrieval of another case's evidence. If private embeddings are unavailable, explicitly mark hybrid retrieval **not validated**; do not silently substitute keyword search as a successful Phase 2/3 demonstration.

### 5. Measurable, controlled procedural learning

- Seed at least three synthetic historical PA cases with administrative review steps, evidence status, and outcomes; reserve at least one **held-out** synthetic case not used to propose a procedure.
- Record a baseline administrative checklist and have Phase 3 **propose** an improved checklist based on the historical outcomes. Include source case IDs, rationale, version, and status `proposed`.
- Evaluate baseline vs candidate on held-out fixtures using deterministic measures: required-documentation gaps identified, unnecessary follow-up requests, and number of administrative review steps. Never invent improvement percentages or clinical accuracy metrics.
- Reject any proposal that skips required evidence, crosses case boundaries, or changes medical/coverage criteria. Only a trusted human/admin script can mark an evaluated procedure `approved`; preserve approver, timestamp, evaluation evidence, and previous versions.
- On new PA-1050, Phase 3 retrieves the **approved** version, applies the administrative checklist, and displays provenance. Prove proposed/retired versions are not applied. This is controlled procedural memory, **not autonomous clinical learning**.

### 6. Repeatable deploy, seed, reset, and teardown

Provide documented commands (actual flags verified against implemented scripts) for:

```bash
terraform -chdir=infra init
terraform -chdir=infra fmt -check
terraform -chdir=infra validate
terraform -chdir=infra plan -out=tfplan
terraform -chdir=infra apply tfplan
python scripts/seed.py --run-id demo-001
python scripts/index_search.py --reset --run-id demo-001
python scripts/reset_demo.py --run-id demo-001 --phase all
python -m pytest -q
terraform -chdir=infra destroy
```

- Use secure remote Terraform state with encryption, locking, access control, and no committed state/plan files; document backend bootstrap and authentication. `.gitignore` must exclude `*.tfstate*`, `*.tfplan`, `.terraform/`, secrets and local environment files.
- Agent creation must be idempotent (upsert or version as supported), use checked-in phase instructions/tool manifests, and output all three exact agent names/versions. Terraform owns infrastructure; supported SDK/API scripts may manage agent definitions if Terraform does not support them. Record the boundary explicitly.
- A reset must clear **only** the selected synthetic `demoRunId` from application Cosmos DB and Search, restore fixtures, and reindex. It must **never** delete Foundry-managed conversation/state containers or other runs. Use new playground conversations to test recall; optionally generate unique run IDs to avoid stale history.
- Include a cleanup script and cost notes for VM/Bastion, Cosmos throughput, Search tier, and model usage. Do not leave resources running unintentionally after the demo.

### 7. Explicit go/no-go acceptance tests and Monday priorities

| Gate | Required proof | Go/no-go |
| --- | --- | --- |
| G0 — platform | Official docs/region/API/model/embedding/private MCP support verified; roles and quotas recorded | No-go on unsupported current Foundry APIs or tool networking. |
| G1 — private connectivity | Bastion -> jumpbox -> new Foundry playground; Prompt Agent -> authenticated private MCP; MCP -> private Cosmos and Search; DNS and public-access denial tests | No-go if tool calls require public exposure or identity bypass. |
| G2 — Phase 1 | `pa-memory-phase1` saves and recalls PA-1042 across new conversations; unauthorized phase tools denied | Minimum live demo go. |
| G3 — Phase 2 | `pa-memory-phase2` uses real hybrid Search, reconciles DOC-PA1042-02, preserves history and provenance, rejects ambiguous updates | Phase 2 go only if hybrid and audit tests pass. |
| G4 — Phase 3 | `pa-memory-phase3` proposes/evaluates procedure, admin approves, new PA-1050 applies only approved version | Phase 3 go only with held-out evaluation and approval boundary. |
| G5 — rehearsal | All three agents run from playground after reset; runbook, prompts, traces, test logs, cost and teardown documented | Demo-ready only after actual end-to-end rehearsal. |

For every gate, store commands, timestamp, actual outcome, owner, evidence link or log path, and blocker in `docs/VALIDATION.md`. Report `PASS`, `FAIL`, or `NOT TESTED`; never infer success from Terraform plan alone. Monday priority remains **G0/G1/G2 first**, then G3, then G4. If time runs out, clearly identify incomplete phases rather than relaxing isolation, faking results, or claiming production readiness.

## Synthetic use case: PA-1042
- Synthetic case ID: `PA-1042`
- Therapy: fictitious specialty medication `Therapy-X` (avoid asserting real drug-specific criteria).
- Initial state: provider clinical documentation incomplete; medication trial history and required lab evidence not yet received.
- Phase 1: reviewer records case status, outstanding evidence and follow-up preference. New playground conversation retrieves the case state.
- Phase 2: new synthetic provider note confirms a documented previous therapy trial and a lab result. The agent extracts candidate facts, cites the synthetic source, reconciles missing-evidence flags, preserves superseded records, and asks for review if uncertain.
- Phase 3: across synthetic example cases, the agent identifies a candidate administrative review sequence (check required documentation early), evaluates it against held-out cases, and stores it as **proposed**. A deterministic human-approval fixture activates the versioned procedure. On a fresh synthetic case, the agent retrieves and follows the approved procedure. No automated policy or medical decision changes.

## Memory data model
Cosmos DB for NoSQL, partition by `/demoRunId` for the small demo, with mandatory `caseId` filtering for case-specific items (or use a hierarchical partition key if supported and validated). Keep all data synthetic.
- `case_memories`: id, demoRunId, caseId, type, key, value, status, sourceId, sourceTimestamp, recordedAt, version, confidence/uncertainty, actor.
- `memory_history`: id, demoRunId, caseId, priorMemoryId, replacementMemoryId, action, reason, timestamp, sourceId.
- `procedures`: id, demoRunId, scope, version, status (`proposed|approved|retired`), steps, evidenceCaseIds, evaluationSummary, approvedBy, approvedAt.

Prefer deterministic schema validation and optimistic concurrency (ETags) over elaborate semantic search. Avoid LLM-generated confidence scores masquerading as calibrated probabilities. Explicitly distinguish **missing evidence** from **negative clinical evidence**.

## MCP operations (minimum; enforce per-agent allowlists)
- `get_case_memory(case_id)`
- `save_case_memory(case_id, key, value, source_id)`
- `reconcile_case_memory(case_id, candidate_facts, source_id)` — validation, conflict handling, version history; require clear provenance.
- `get_approved_procedure(scope)`
- `propose_procedure(scope, steps, evidence_case_ids)`
- `approve_procedure(procedure_id, approver)` — **not exposed as an unrestricted agent tool**; perform through explicit trusted demo/admin action after review.
- `search_case_evidence(case_id, query)` (Phase 2/3; hybrid Search with scope filters)
- `search_approved_procedures(scope, query)` (Phase 3; revalidate approval in Cosmos DB)
- `get_memory_audit(case_id)` (read-only)

The server, not the model, must enforce valid case IDs, tool authorization, allowed mutations, schema, provenance and idempotency. In the demo, treat approval as a controlled test fixture or administrative script; do not allow the model to self-approve.

## Three deliverable phases and acceptance tests

### Phase 1 — Persistent case memory (`pa-memory-phase1`)
- Seed PA-1042 with incomplete documentation.
- From playground: write a review note via a memory tool; start a **new conversation**; retrieve the note and outstanding items.
- Verify the retrieved content came from Cosmos DB rather than prior chat context.
- Tests: CRUD, demoRunId/case isolation, case ID validation, new-conversation recall, no invented facts; verify no Search tool is exposed.

### Phase 2 — Automatic extraction and reconciliation (`pa-memory-phase2`)
- Add a synthetic provider-note text fixture. Agent extracts only supported facts and sends structured candidates to reconciliation tool.
- Use hybrid Search to locate relevant synthetic evidence/potential conflicts; reconcile two previously missing items in Cosmos DB; retain source provenance and prior memory history.
- Distinguish uncertain/contradictory claims and require reviewer confirmation rather than silently overwriting.
- Tests: extraction precision on fixed fixtures, hybrid retrieval with filters and citations, contradiction behavior, duplicate replay/idempotency, audit history.

### Phase 3 — Procedural learning with approval (`pa-memory-phase3`)
- Use several **synthetic** PA cases and recorded administrative outcomes. Extract candidate process improvement, evaluate on held-out fixtures, and propose a versioned procedure.
- Explicitly approve with trusted admin step. On new case PA-1050, retrieve the approved procedure and show administrative checklist ordering.
- Use hybrid Search to locate related approved procedures and evidence, revalidate approval in Cosmos DB. Compare baseline vs approved procedure using deterministic counts (missing evidence identified, unnecessary follow-up steps) rather than fabricated productivity percentages.
- Tests: proposed procedures not used, approved procedures used, retired procedures excluded, regression/safety fixtures.

## Sample playground prompts

### Phase 1 — Select `pa-memory-phase1` in the playground
1. `Open synthetic case PA-1042. What documentation is outstanding? Show only information you retrieved from the case memory tool.`
2. `Remember for PA-1042: the reviewer requested a provider follow-up for the missing medication trial history and lab evidence. Mark the case as awaiting documentation. Do not make an authorization decision.`
3. **Start a new playground conversation:** `Resume PA-1042. What was the last review status, what evidence is missing, and what is the next administrative action? Cite the stored memory entries.`

### Phase 2 — Select `pa-memory-phase2` in the playground
1. `For synthetic case PA-1042, process this provider update: "The provider supplied a documented prior Therapy-A trial dated November 20, and a lab result collected December 10. Both documents are attached to source DOC-PA1042-02." Extract supported facts and reconcile the outstanding-documentation memory. Show what changed and preserve the old state.`
2. `Search the synthetic evidence for PA-1042 using hybrid retrieval. What changed, which source supports each update, and which items still require human validation? Show source IDs.`
3. `The provider says the lab result may belong to a different case. Do not overwrite confirmed evidence without validation. How will you handle this conflict?`

### Phase 3 — Select `pa-memory-phase3` in the playground
1. `Review the synthetic PA case outcomes in the seeded fixture. Propose an administrative documentation-check sequence that could reduce unnecessary follow-ups. Do not activate the proposal.`
2. **Admin approval action, outside the agent:** approve the evaluated procedure version using the trusted fixture/script, then show the audit record.
3. **Start a new playground conversation:** `Search for the relevant approved administrative procedure, then open synthetic case PA-1050. Apply the currently approved administrative review procedure and show the checklist, provenance, and any missing evidence. Do not recommend or issue a coverage decision.`

## Repo layout
```
SQUAD_BOOTSTRAP.md
README.md
.github/copilot-instructions.md
infra/{versions.tf,providers.tf,main.tf,variables.tf,outputs.tf,terraform.tfvars.example}
app/memory_mcp/{server.py,storage.py,search.py,schemas.py,requirements.txt,Dockerfile}
agent/{create_or_update.py,phase1/instructions.md,phase1/tools.json,phase2/instructions.md,phase2/tools.json,phase3/instructions.md,phase3/tools.json}
data/{cases.json,provider_updates.json,procedure_examples.json}
demo/{RUNBOOK.md,PROMPTS.md,EXPECTED_RESULTS.md}
scripts/{seed.py,index_search.py,reset_demo.py,approve_procedure.py,verify_network.sh,cleanup.sh}
tests/{test_memory.py,test_reconciliation.py,test_procedures.py,test_search.py,test_agent_boundaries.py,test_tools.py}
docs/{ARCHITECTURE.md,INFRA_IDENTITY_MATRIX.md,SECURITY.md,VALIDATION.md,DECISIONS.md}
```

## Squad roles and ownership
- **Architect/lead:** Validate current new-Foundry architecture, network-isolated Prompt Agent tool compatibility, design decisions and scope; own end-to-end acceptance.
- **Terraform/network engineer:** VNet, private endpoints/DNS, Bastion/jumpbox, Standard Agent Setup dependencies, capability host, RBAC, model and embedding deployments, Container Apps, Cosmos DB, and Azure AI Search.
- **Backend engineer:** Minimal private MCP service, Cosmos DB schema, Search index/query integration, extraction/reconciliation validation, procedure workflow and fixtures.
- **Agent/demo engineer:** Three Prompt Agent definitions, per-phase tool registration, playground prompts, synthetic cases, repeatable seed/reset and demo runbook.
- **Test/security engineer:** Network validation, negative tests, identity, synthetic-data checks, deterministic phase evaluations and cleanup.

Parallelize only independent **P0/P1** tasks after the architect confirms the network/tool path. Do not assign P2/P3 implementation until the recorded G2 PASS. Do not create competing Terraform configurations or duplicate services.

## Mandatory execution priority — hard stop/go gates

**Primary Monday, December 14, 2026 deliverable: P0 and P1 PASS.** The network-isolated environment is mandatory because the bare-bones public architecture was blocked by governance policies. Do not retry a public endpoint or relax Azure Policy to meet the deadline.

### P0 — Policy-compliant infrastructure and private connectivity (G0 + G1)
- Confirm policy constraints and allowed resource SKUs/configurations before Terraform apply. Capture the actual policy denial IDs/messages from the earlier public attempt when available; do not invent them.
- Deploy only the resources required for an end-to-end Essential Memory path: new Foundry project and model, Standard Agent Setup prerequisites, private networking/DNS, Bastion/jumpbox, authenticated private MCP service and Cosmos DB. Foundry platform-state dependencies remain separate from custom memory.
- Validate access from Bastion to the jumpbox and the **new Foundry playground**; run an actual authenticated `pa-memory-phase1` MCP tool call that writes and reads a synthetic Cosmos DB memory record. Verify network and identity traces and public-access restrictions.
- Record **G0 and G1 PASS** with actual evidence in `docs/VALIDATION.md`. Terraform plan/apply success alone is insufficient.

### P1 — Essential Memory, end to end (G2)
- Configure `pa-memory-phase1` with only the minimum read/write MCP tools. Seed synthetic PA-1042 and isolate it by `demoRunId`/`caseId`.
- In the Foundry playground, save PA-1042's outstanding medication-trial and lab documentation through MCP. Start a **new conversation**, retrieve the persisted case memory through MCP, and show matching Cosmos DB records and MCP traces.
- Test repeatability after reset/reseed; validate unauthorized/cross-case tool calls are rejected and no native Foundry Memory Store is used.
- Mark **G2 PASS** only when the entire sequence is independently reproducible and evidenced in `docs/VALIDATION.md`.

### Mandatory development freeze until P1 passes
- **Do not implement, configure, deploy, test, or assign parallel engineering work for P2 or P3 before G2 is PASS.** This includes Phase 2/3 agent definitions, extraction/reconciliation code, procedure logic, Search hybrid indexes, embeddings, and other infrastructure solely needed for later phases.
- Squad may retain the existing P2/P3 requirements and dependencies as documentation only; do not start implementation work or speculative scaffolding for them.
- If P0 or P1 fails, use all available engineering capacity to diagnose and remediate it. Do not treat a partially working local test, Terraform success, or a response generated from conversation context as passing evidence.
- The Squad lead must explicitly record the **G2 PASS / authorization to proceed** decision before opening any P2 work. No implicit gate passage.

### After P1 passes — optional sequential follow-on work
- **P2 (G3):** Implement `pa-memory-phase2`, automatic extraction, deterministic reconciliation, audit and private Azure AI Search hybrid retrieval. Start only after the recorded G2 PASS; validate G3 before proceeding.
- **P3 (G4):** Implement `pa-memory-phase3`, historical outcome analysis, proposed procedure, held-out evaluation, trusted approval and approved reuse. Start only after recorded G3 PASS.
- **G5:** Rehearse whichever phases have passed, documenting PASS/FAIL/NOT TESTED. Never represent unimplemented phases as complete.
- **Success on Monday is P0 + P1 working end to end.** P2/P3 are stretch deliverables, not reasons to jeopardize Essential Memory.

## Build sequence and stop/go gates
**Gate 0 — first (see implementation contract G0):** Verify latest official Microsoft Learn guidance, exact resource APIs, region/model/tool support, quota, Standard Setup dependencies, private MCP support, and browser access from jumpbox. Record URLs and findings in `docs/DECISIONS.md`. Fail closed if the architecture is unsupported. Do not use `foundry-classic` docs or legacy hub examples.

**Gate 1 — infrastructure and private connectivity (see G1):** `terraform fmt`, `terraform validate`, `terraform plan`; deploy private Foundry project, network, dependencies, jumpbox/Bastion and minimal MCP endpoint, and private Azure AI Search. Verify private DNS and no public data-plane exposure. Document cloud policy blockers.

**Gate 2 — Phase 1 (see G2):** `pa-memory-phase1` can call MCP from playground and persist/retrieve case memory across new conversations. This is the minimum viable live demo.

**Gate 3 — Phase 2 (see G3; blocked until G2 PASS):** `pa-memory-phase2` hybrid retrieval, provider-update extraction and audited reconciliation work with seeded fixtures.

**Gate 4 — Phase 3 (see G4; blocked until G3 PASS):** `pa-memory-phase3` approved-procedure retrieval, versioned proposal, deterministic approval, and approved procedure reuse work with a fresh case.

**Gate 5 — rehearsal (see G5):** Reset/seed and reindex, verify three distinct agents and their allowed tools, run prompts end-to-end from jumpbox, inspect tool traces and Cosmos records, document expected outputs and fallback screenshots/logs. Do not substitute a local-only demo without clearly labeling the limitation.

## Monday delivery priority

- **P0 (G0 + G1):** Policy-compliant private infrastructure and an authenticated playground → private MCP → Cosmos DB operation, with evidence.
- **P1 (G2):** Essential Memory save, fresh-conversation retrieval, Cosmos DB/tool-trace verification and repeatable reset. **This is the primary delivery goal alongside P0.**
- **P2 (G3):** Intelligent Memory with private hybrid retrieval and audited reconciliation — **do not start until G2 PASS**.
- **P3 (G4):** Adaptive Memory with approved procedure reuse and evaluation — **do not start until G3 PASS**.

No parallel P2/P3 engineering before P1 is validated. If P0/P1 is blocked, remediate the blocker instead of expanding scope. The mandatory gates above override any general instruction elsewhere to parallelize implementation.

## Definition of done
- No classic/hub resources or APIs; exact new Foundry resource/project verified.
- Terraform source, variables, README, secure state backend, identity matrix, plan/validation instructions and teardown included.
- Network isolation verified for all applicable data-plane services; Bastion/jumpbox access demonstrated.
- All **three named Prompt Agents** visible and independently runnable in the **new Foundry playground**, with verified phase-specific tool permissions and successful private MCP calls.
- Phase 1/2/3 prompts, fixtures, expected results and independent reset procedure committed.
- Azure AI Search private endpoint, one index, hybrid query/filter tests, deterministic reindex, and Cosmos DB source-of-truth checks verified.
- All three phases have executable deterministic tests and evidence, plus explicit G0-G5 PASS/FAIL/NOT TESTED records; unsupported/unvalidated pieces clearly marked.
- Synthetic data only; no coverage decisions or unapproved clinical-policy changes.

## Authoritative documentation to consult
- https://learn.microsoft.com/en-us/azure/foundry/how-to/create-resource-terraform
- https://learn.microsoft.com/en-us/azure/foundry/agents/overview
- https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/prompt-agents
- https://learn.microsoft.com/en-us/azure/foundry/agents/environment-setup
- https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/virtual-networks
- https://learn.microsoft.com/en-us/azure/foundry/how-to/configure-private-link
- https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/model-context-protocol
- https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/toolbox-network-isolation
- https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/openapi
- https://learn.microsoft.com/en-us/azure/search/hybrid-search-overview
- https://learn.microsoft.com/en-us/azure/search/vector-search-overview
- https://learn.microsoft.com/en-us/azure/search/search-security-overview

Use these as starting points, verify current revisions and supported deployment paths, and record any differences discovered.
