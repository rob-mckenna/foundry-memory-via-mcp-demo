# Bare-bones deployment contract

Updated: **2026-12-12T15:48:52-05:00**. Target: **Monday, December 14, 2026**.
Owner: **architect**. Terraform infrastructure is deployed; this is the Gate 0 contract and governance reassessment, not verified application integration.
See [VALIDATION.md](VALIDATION.md) for executed evidence and unresolved prerequisites.

## 1. Scope and release boundary

Use one **new Microsoft Foundry** account (`kind: AIServices`, `allowProjectManagement: true`), one child project and three saved, versioned **ordinary Prompt Agents**:
`pa-memory-phase1`, `pa-memory-phase2`, `pa-memory-phase3`.
Use the new Foundry **Build → agent → Playground → Tools → Custom → MCP** experience.
Do not use classic projects, hubs, Hosted Agents, the Copilot harness, native Memory Store APIs, Search, private networking or a custom UI.

At 15:11:26, G0 passed the bootstrap's platform-support and prerequisite checks, superseding the initial FAIL. Cosmos and the documented Functions sample dependency providers are Registered, current local Functions tooling and new Foundry SDK are usable, and a real local Functions host forwarded authenticated, phase-scoped MCP requests with negative cases. Official sources establish the **new** Prompt Agent playground's authenticated remote MCP support.

**Current G0 is FAIL for this deployment environment's public-architecture prerequisite**, following actual Terraform deployment and independent governance verification at 15:48:52. This is an environment incompatibility, **not a reversal of documented platform support**. Inherited Modify disables public access to application Cosmos and Functions Storage. G1 requires the actual playground → deployed Functions → application Cosmos trace and remains **NOT TESTED**, as do G2-G5. Section 8 records the precise release hold.

The existing unrelated West US 3 Foundry account/project was inspected read-only and is **not** this demo's deployment; its public access is disabled. Do not import, modify or repurpose it. The dedicated demo's new AIServices account has project management enabled and public access Enabled.

## 2. Exact resource and API versions

| Surface | Contract | Verification |
|---------|----------|--------------|
| Foundry account and child project | `Microsoft.CognitiveServices/accounts@2026-11-01`, `accounts/projects@2026-11-01`; account `S0`, system-assigned identity, project identity, public access | Current stable official ARM references and live provider metadata; GET account/project listing accepted this version |
| Model deployment | `Microsoft.CognitiveServices/accounts/deployments@2026-11-01` | Current official ARM reference; subsequent Terraform apply and live GET confirm Succeeded, Standard, exact model/version, capacity 10 |
| Saved agents and versions | New project endpoint `https://<account>.services.ai.azure.com/api/projects/<project>`; REST `/agents?api-version=v1`; definition `kind: prompt` | Current Prompt Agent quickstart; live agent data-plane access NOT TESTED |
| SDK choice for agent owner | Python **`azure-ai-projects==2.12.0`**, **`azure-identity==1.27.1`** | Current stable packages installed into ignored project-local `.tools\foundry-sdk`; new PromptAgentDefinition/MCPTool imports and exact definition serialization PASS. Existing global 1.1.0b4 retained |
| Foundry project connections | `Microsoft.CognitiveServices/accounts/projects/connections@2026-11-01`; `category: RemoteTool`, `authType: CustomKeys`, `credentials.keys` dictionary; reference through `project_connection_id` | Official versioned ARM schema and live metadata; SDK connection reference serialization PASS; deployed connection injection is G1 NOT TESTED |
| Functions app / Flex plan | `Microsoft.Web/sites@2025-03-01`, `serverfarms@2025-03-01`; Linux Flex Consumption `FC1`, Python 3.12 | Official app reference and live provider metadata; West US 3 Flex and Python 3.12 runtime returned |
| Application Cosmos NoSQL | `Microsoft.DocumentDB/databaseAccounts@2026-03-15`; `sqlDatabases`, `sqlDatabases/containers`, `sqlRoleAssignments` also **2026-03-15**; single West US 3 region | Official versioned references and live metadata; provider **Registered** after authorized registration |
| Function host/deployment Storage | `Microsoft.Storage/storageAccounts@2026-09-01`; Standard LRS, HTTPS/TLS, managed-identity access | Official reference and live metadata |
| Optional user-assigned identity if required by the runtime | `Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30` | Live metadata; do not add unless the chosen host/deployment identity path needs it |
| Trace dependencies | `Microsoft.Insights/components@2020-02-02`, workspace `Microsoft.OperationalInsights/workspaces@2026-03-01` | Live West US 3 metadata; official workspace reference. Workspace-backed tracing is required by the agent quickstart and later trace gates |
| Azure role assignments | `Microsoft.Authorization/roleAssignments@2022-04-01` | Live provider metadata and permissions GET accepted this version |
| Regional quota read | `/locations/westus3/usages?api-version=2023-05-01` | Live GET succeeded |
| Regional capacity read | `/locations/westus3/modelCapacities?api-version=2026-11-01&modelFormat=OpenAI&modelName=gpt-4.1-mini&modelVersion=2025-04-14` | Live GET succeeded |

Some latest infrastructure versions advertised by Azure were absent from the official template documentation (404 for Web 2026-08-01, Cosmos 2026-07-15, Storage 2026-12-01). Use the **documented, live-advertised pins above**, not guessed schema or unverified “latest” properties. The child Cosmos references were confirmed during Cycle 2; Terraform owns provider pins, actual resource bodies and deployment validation. Architect executed no resource PUT; Terraform subsequently applied the dedicated infrastructure.

## 3. Model, region and capacity

- **Every customer-created Azure resource stays in West US 3 (`westus3`).**
- Candidate deployment: `gpt-4.1-mini`, version **2025-04-14**, format **OpenAI**, SKU **Standard** (regional, not GlobalStandard/DataZoneStandard), deployment name `pa-memory-model`.
- Initial capacity: **10 model capacity units**, subsequently allocated by Terraform and independently confirmed Succeeded by deployment GET at 15:47:09. This is a deployment parameter, not a measured throughput promise; no inference was executed.
- Live model catalog returned `agentsV2=true`, `responses=true`, `chatCompletion=true` and a Standard SKU.
- Live quota key is **`OpenAI.Standard.gpt4.1-mini`** (no hyphen between `gpt` and `4`). Used **0**, limit **5000**, raw unit **Count**. Do not mislabel this value as measured TPM.
- The regional capacity API returned **availableCapacity=5000** for this exact version/SKU in West US 3. This is a point-in-time capacity observation, **not a reservation or successful deployment**.
- Official Agent Service region/tool tables include West US 3, Responses, agents and MCP; the model table includes gpt-4.1-mini MCP support. “Azure Functions” native tool support is a different column and is not the remote MCP integration used here.
- Terraform must recheck quota/capacity before any apply. If unavailable, keep West US 3, fail the gate and request capacity; do not silently switch SKU/region.

## 4. Authenticated Functions MCP strategy

**Selected supported design:** one public HTTPS Functions app, **stateless Streamable HTTP**, official Python MCP SDK hosted as a **Functions custom handler (public preview)** on Flex Consumption. Local compatibility was tested with **Core Tools 4.17.0**, **Python 3.12.10** and **`mcp==1.30.0`**. The official sample requires Core Tools **4.5.0+**; the earlier 4.0.6518 executable was genuinely too old for this chosen path, not merely the extension fallback.

The documented `configurationProfile: mcp-custom-handler` enables HTTP proxying and arbitrary routes; the original request headers are forwarded to the custom handler. This is needed to enforce verifiable phase scopes in application middleware. Use `AzureWebJobsFeatureFlags=EnableMcpCustomHandlerPreview`, `functionAppConfig.runtime.name=python`, `version=3.12` and `PYTHONPATH=/home/site/wwwroot/.python_packages/lib/site-packages` for the deployed package, matching the official Python hosting sample. Retain host-level `customHandler.http.defaultAuthorizationLevel=function`; do not copy the sample's anonymous/OAuth setting into this key-authenticated design.

A disposable loopback-only host used that actual profile to validate three MCP routes, SDK tool discovery/calls and scope denials. It was stopped and removed. No production host/code has been implemented.

Expose three routes in that single server:

| Agent | Route | Allowed tools |
|-------|-------|---------------|
| `pa-memory-phase1` | `/mcp/phase1` | `get_memory`, `save_memory` |
| `pa-memory-phase2` | `/mcp/phase2` | Phase 1 plus `reconcile_memory`, `get_case_history` |
| `pa-memory-phase3` | `/mcp/phase3` | Phase 2 plus `get_procedures`, `propose_procedure`; `get_historical_outcomes` only if needed |

Create **three distinct project connections**, named `pa-memory-phase1-connection`, `pa-memory-phase2-connection`, `pa-memory-phase3-connection`, each targeting only its matching route. The supported ARM shape is `category: RemoteTool`, `authType: CustomKeys`, `credentials: { keys: { "x-functions-key": "<host-key>", "x-memory-scope-key": "<phase/run-scoped-key>" } }`. Supply actual credential values securely in memory, not tracked files, logs or Terraform plaintext state. The new playground's key-based authentication corresponds to this supported custom-header connection path; configure/reuse the exact connection rather than switching to shared MI.

The host key authenticates entry; the application credential is the authoritative server-side scope identity. A host key alone must never grant tool access. The custom-handler route and credential must agree.

The **trusted server-side credential registry**, not tool arguments, binds each application credential to:

- One immutable phase and active `demoRunId`.
- A finite seeded case allowlist: phases 1/2 use PA-1042; phase 3 may use PA-1042, PA-1001/1002/1003 and held-out PA-1050.
- Permitted operations and expiry/revocation. Reauthenticate every request; a session ID is not authorization.

Reject unknown/expired credentials, wrong route, unauthorized tools and run/case mismatches **before Cosmos access**, including tool discovery. Never trust `agent_name`, a route alone, connection labels or `allowed_tools` as security. Keep key material out of prompts, traces, Git and Terraform plaintext state; provision connections through a secure owner-operated mechanism. Project editors can access shared connection secrets, so this design isolates configured **connections**, not hostile project administrators. Limit project access accordingly.

This two-header, three-route design is supported by the official connection/custom-handler primitives, and original scope-header forwarding plus phase/run/case denial was **proven locally through Functions**. It **has not been proven in the playground**, and local Core Tools did not validate the deployed host key. MCP and agent-demo must execute remote per-phase discovery/calls and wrong-key/wrong-route/cross-scope denial as **G1 integration acceptance**, not label a missing deployment as unsupported platform. No undocumented identity forwarding is assumed.

### Other supported paths and constraints

- Built-in Functions MCP extension: Streamable HTTP `/runtime/webhooks/mcp`; legacy SSE `/runtime/webhooks/mcp/sse`; system key `mcp_extension`. It is not chosen because per-request scoped header enforcement in the selected language's trigger context was not verified. The extension currently requires Core Tools **4.0.7030+** and Python `azure-functions>=1.24.0`.
- Foundry supports Entra agent identity generally, but the **Functions integration article explicitly limits Functions to shared project managed identity**. A shared project token alone cannot distinguish these three agents; do not select it as phase authorization.
- Entra project MI remains an alternative entry-auth layer only if combined with a separately verified scoped credential/route design. Do not mix unsupported connection auth settings or assume both can be injected by one connection.
- Custom OAuth is supported by Functions/Foundry but adds app registration, consent and redirect handling, and user identity alone is not phase identity. Generic `UserEntraToken` passthrough is not assumed for custom Functions endpoints.
- Authenticate calls to Foundry with **Entra**, not a Foundry API key: authenticated MCP tools are incompatible with project Responses API-key authentication.
- Initial MCP tool approval is `always`; review actual tool/arguments in the playground. Tool approval is **not** procedure approval.
- Stateless JSON responses avoid depending on in-memory sessions across scale-out. Keep calls short; use the documented MCP timeout limit and test retries/idempotency.

## 5. Identity and state separation

Foundry **Basic setup** uses Microsoft-managed conversation/file/vector/platform state and a Microsoft-managed Key Vault by default. Do **not** provision customer Search, a capability host, BYO platform Cosmos or BYO platform Storage. Basic state does not provide application memory, and its service-managed residency is not a claim that every internal service instance is in West US 3.

Application memory is a separate customer Cosmos NoSQL database with `case_memories`, `memory_history`, `procedures`. The Functions identity uses Cosmos **data-plane RBAC** scoped to that database; management Contributor is not a data-access grant. No Foundry agent receives direct application Cosmos permissions. Host/deployment Storage is a Functions dependency, not a memory shortcut.

MCP owns expected version/ETag, idempotency, provenance, evidence/type/status/size validation, immutable history and `CREATE`/`NO_CHANGE`/`SUPERSEDE`/`REVIEW_REQUIRED`/`CONFLICT`/`REJECT`. Missing evidence is not evidence that a clinical event did not occur. Procedures require versioned supporting cases, rationale, held-out evaluation and a separate trusted admin approval path. No approval tool is exposed to agents; agents may retrieve/apply **approved** versions only. All application operations use MCP, including a separately authenticated trusted-admin control path, never an agent-facing approval tool.

Squad's `orphan` runtime state is unrelated to both Foundry state and demo Cosmos. All mutable Squad history, decisions, identity, memory and audit use governed tools. Static team/charter/routing/casting configuration remains on normal source disk.

## 6. Resolved prerequisites and remaining owner acceptance before December 14

| Blocker / release requirement | Named owner | Required action |
|-------------------------------|-------------|-----------------|
| Cosmos registration | architect — RESOLVED | `az provider register --namespace Microsoft.DocumentDB --wait` completed; read-back Registered at 14:55:49 |
| Documented self-hosted sample dependency `Microsoft.App` | architect — RESOLVED | Read showed NotRegistered; provider registration completed and read-back Registered at 15:11:26. This creates no Container App or other application resource |
| Old Functions executable and selected-profile compatibility | architect — RESOLVED locally | Global Chocolatey update was denied by ACLs and stopped, with original 4.0.6518 still usable. Installed official 4.17.0 in `.tools\functions-core-tools`; binary signature Valid. Actual profile/header/routes/tool/scope probe PASS |
| Old global Foundry SDK | architect — RESOLVED locally | 1.1.0b4 lacks PromptAgentDefinition. Isolated 2.12.0 + identity 1.27.1 imports and exact agent/MCP serialization PASS; global package retained |
| Phase-distinguishable authenticated deployed playground connectivity | mcp + agent-demo — G1 NOT TESTED | Securely create the exact RemoteTool/CustomKeys connections and validate both headers, allowlists, expiry and cross-route/run/case denial; tester captures actual remote traces |
| Demo project/model/agent data plane | terraform + agent-demo — G1 NOT TESTED | Implement the minimal dedicated slice below; explicitly assign Foundry User / Project Manager as needed, allocate the verified regional model and connect the new playground |
| Azure MCP Foundry credential discovery timed out | architect | CLI ARM fallback already passed; repair the tool's Azure credential context if MCP management operations are used. Do not treat this as a failed Azure CLI login |
| Required public dependency access forced Disabled | governance authority + architect — BLOCKED | Resolve inherited management-group Modify through an authorized compliant decision before releasing G1; no policy bypass or private-network substitution |
| Retained deployed resources / cleanup | coordinator + terraform | Confirm authorized retention or teardown; Terraform owns cost evidence, provider pins and cleanup only of the dedicated demo resource group. Retention is billable |

No cost-bearing validation resource was essential to prove Architect's local hosting and support, so Architect created none. Provider registration is not an application deployment. Terraform's subsequent apply created billable resources, including provisioned shared Cosmos throughput of 400 RU/s. Model calls, Flex execution, storage and trace ingestion/retention can incur charges; Terraform owns cost evidence and cleanup.

## 7. Minimal G1 vertical-slice execution contract

This is the precise owner handoff. Terraform has executed infrastructure apply; application deployment and integration remain unverified and **held pending Section 8's governance decision**:

1. **terraform:** one dedicated West US 3 resource group; new AIServices S0 account (`allowProjectManagement=true`) and Basic child project; one **Standard gpt-4.1-mini 2025-04-14** deployment named `pa-memory-model`, initial capacity 10; one FC1 Linux/Python 3.12 Functions app; Function host/deployment Blob Storage; one single-region Cosmos NoSQL account/database and the three specified containers; minimal workspace-backed tracing. Use the pinned APIs above, managed-identity Storage/Cosmos access and database-scoped Cosmos data-plane RBAC. No Search, capability host, VNet/private endpoint, Container App or extra model deployment.
2. **mcp:** implement the verified stateless custom-handler transport and three phase routes. Start with `get_memory`/`save_memory` plus server credential-to-phase/run/case enforcement and a synthetic G1 run; expose higher-phase tools only when implemented. Host authentication requires `x-functions-key`; application authorization independently requires the matching scoped credential. Store only credential hashes plus trusted scope bindings in server configuration if possible. Enforce payload/version/idempotency/provenance contracts before any Cosmos mutation.
3. **agent-demo:** securely create the three **RemoteTool / CustomKeys** connections through connection API 2026-11-01, with per-route target and both credential header names. Create/version the ordinary Prompt Agents via SDK **2.12.0** `agents.create_version` or REST `/agents?api-version=v1`, each with `model=pa-memory-model`, matching `project_connection_id`, nonempty `allowed_tools` and `require_approval=always`. The current SDK serialized these exact fields successfully. The minimal first integration targets Phase 1; three-route local probes do not assert all application phases exist.
4. **tester:** in **new Foundry → Build → agent → Playground**, select the matching custom MCP connection, discover tools, approve the expected request, and capture one synthetic confirmed MCP → Cosmos read/write plus missing/wrong host key, wrong scope key/route/tool/run/case denials and no unauthorized mutation. This is **G1**, not a local test or documentary PASS. Fresh-conversation memory/reconciliation/procedure evaluation remain G2-G5 and out of this dispatch.

Project/platform state remains Basic Microsoft-managed state. All application memory goes through MCP to the customer Cosmos database; agents get no direct Cosmos access. If G1 discovers connection-header delivery or deployment limitations, record that concrete failure and revise the contract—do not pre-emptively call the documented platform unsupported.

## 8. Actual deployment and inherited governance release hold

Independent read-only verification completed **2026-12-12T15:48:52-05:00**:

- Terraform's nonsecret `infra\artifacts\handoff.json` reports dedicated new Foundry/project/model, FC1 Function, application Cosmos database/three containers, host/deployment Storage and workspace-backed Insights in West US 3. It reports `package_ready=false`; no application package/playground connectivity is claimed.
- Live GET confirms the demo Foundry account is `AIServices`, West US 3, `allowProjectManagement=true`, `publicNetworkAccess=Enabled`, provisioning Succeeded. Exact Standard gpt-4.1-mini 2025-04-14 deployment is Succeeded with capacity 10. Earlier 0/5000 quota observations are historical, not current post-apply usage.
- Live Cosmos GET confirms Succeeded, single West US 3 region, `publicNetworkAccess=Disabled`. Live Storage GET confirms Succeeded, westus3, `publicNetworkAccess=Disabled` despite `networkRuleSet.defaultAction=Allow`.
- ARM activity-log **Succeeded modify** events at **20:39:58.1057449Z** (Cosmos) and **20:39:58.1795715Z** (Storage) name management-group assignment **MCAPSGovDeployPolicies**, definitions **CosmosDB_PublicNetwork_Modify** and **StorageAccount_PublicNetwork_Modify**, and `AddOrReplace` on each resource's `publicNetworkAccess` alias. This independently corroborates Terraform's attribution; resource creation can succeed while Policy changes requested settings.
- Policy assignment/state collection queries returned no entries at the requested scope/time. They do **not** prove absence; actual Modify activity events and current resource properties establish this blocker.

**Architectural consequence:** the mandatory public-only Function → application Cosmos/Storage path is unavailable in this environment. Identity/data-plane RBAC does not override network denial. Do not redeploy Enabled repeatedly, change API versions to evade Modify, use keys to evade governance, create exemptions, add VNet/private endpoints or silently switch region/subscription.

**Release/remedy owners before December 14:** governance authority must approve a compliant, narrowly scoped exception or explicitly authorize a compliant environment retaining West US 3 and the public architecture. Architect owns reassessment and G0 release; Terraform rechecks effective properties after an authorized decision. MCP and agent-demo may continue bounded local implementation, but remote G1 acceptance cannot be claimed until dependency paths are available. Tester captures actual authenticated traces afterward. Coordinator must decide authorized retention versus Terraform teardown; resources remain retained and billable unless that action is executed and verified.

This is not a reviewer rejection of Terraform: actual apply succeeded and revealed inherited governance constraints. Architect performed no governance change or cleanup.

## Official sources checked December 12, 2026

- [Prompt agents](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/prompt-agents)
- [Current Prompt Agent quickstart / REST v1 / SDK 2.3.0](https://learn.microsoft.com/en-us/azure/foundry/agents/quickstarts/prompt-agent)
- [Remote MCP support](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/model-context-protocol) (updated December 11)
- [MCP authentication](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/mcp-authentication) (updated December 6)
- [Functions → new Foundry playground integration](https://learn.microsoft.com/en-us/azure/azure-functions/functions-mcp-foundry-tools)
- [Functions self-hosted MCP preview / headers / routes](https://learn.microsoft.com/en-us/azure/azure-functions/self-hosted-mcp-servers)
- [Official Python hosting sample / Core Tools 4.5.0 minimum](https://github.com/Azure-Samples/mcp-sdk-functions-hosting-python)
- [Core Tools supported Windows installation methods](https://learn.microsoft.com/en-us/azure/azure-functions/functions-run-local)
- [Functions MCP tutorial / feature flags / auth](https://learn.microsoft.com/en-us/azure/azure-functions/functions-mcp-tutorial)
- [Functions MCP extension prerequisites and transport](https://learn.microsoft.com/en-us/azure/azure-functions/functions-bindings-mcp)
- [Agent region/model/tool matrix](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/limits-quotas-regions) (updated December 11)
- [Basic versus Standard setup](https://learn.microsoft.com/en-us/azure/foundry/agents/environment-setup)
- ARM references: [account](https://learn.microsoft.com/en-us/azure/templates/microsoft.cognitiveservices/2026-11-01/accounts), [project](https://learn.microsoft.com/en-us/azure/templates/microsoft.cognitiveservices/2026-11-01/accounts/projects), [deployment](https://learn.microsoft.com/en-us/azure/templates/microsoft.cognitiveservices/2026-11-01/accounts/deployments), [Functions app](https://learn.microsoft.com/en-us/azure/templates/microsoft.web/2025-03-01/sites), [Cosmos](https://learn.microsoft.com/en-us/azure/templates/microsoft.documentdb/2026-03-15/databaseaccounts), [Storage](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/2026-09-01/storageaccounts), [workspace](https://learn.microsoft.com/en-us/azure/templates/microsoft.operationalinsights/2026-03-01/workspaces).
- Exact connection schema: [RemoteTool / CustomKeys / keys dictionary](https://learn.microsoft.com/en-us/azure/templates/microsoft.cognitiveservices/2026-11-01/accounts/projects/connections).
- Cosmos child references: [database](https://learn.microsoft.com/en-us/azure/templates/microsoft.documentdb/2026-03-15/databaseaccounts/sqldatabases), [containers](https://learn.microsoft.com/en-us/azure/templates/microsoft.documentdb/2026-03-15/databaseaccounts/sqldatabases/containers), [data-role assignments](https://learn.microsoft.com/en-us/azure/templates/microsoft.documentdb/2026-03-15/databaseaccounts/sqlroleassignments).
- [Azure Policy Modify evaluation before resource-provider processing](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-modify) (updated December 1, 2025; fetched December 12, 2026).
