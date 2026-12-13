# Bare-bones acceptance evidence

Initial platform evidence window: **2026-12-12T14:39:44-05:00 through 2026-12-12T14:51:00-05:00**.
Supporting artifact checks completed after that window; timestamped casting/artifact assertions: **2026-12-12T14:53:05-05:00**.
Cycle 2 prerequisite remediation and local hosting evidence: **2026-12-12T14:54:14-05:00 through 2026-12-12T15:11:26-05:00**.
Post-apply governance reassessment: **2026-12-12T15:47:09-05:00 through 2026-12-12T15:48:52-05:00**.
Target: **Monday, December 14, 2026**. Gate 0 owner: **architect**.

Architect initialized the confirmed team, validated the platform, **registered required providers**, installed isolated current tooling/SDK and executed a disposable **local-only Functions MCP probe**. Architect did **not** deploy infrastructure, create agents/connections, invoke models, run the playground or implement G1-G5. Terraform subsequently applied dedicated infrastructure; independently verified inherited policy restrictions now prevent release of this environment's public-only integration.
Subscription, tenant, principal, resource identifiers and credentials are deliberately omitted.

## Gate verdicts

| Gate | Verdict | Timestamp (-05:00) | Evidence / missing proof |
|------|---------|-------------------|--------------------------|
| G0 — current platform support/prerequisites | **FAIL** | 2026-12-12T15:48:52 | Platform support/local checks passed at 15:11:26, but actual inherited Modify forces demo Cosmos/Storage public access Disabled; required public architecture is unavailable in this environment |
| G1 — Terraform and playground → MCP → Cosmos | **NOT TESTED** | 2026-12-12T15:47:42 | Terraform apply/live infrastructure and scoped identity RBAC verified; inherited policy disables public Cosmos/Storage dependencies. No deployed MCP package, scoped connections or playground → MCP → Cosmos proof |
| G2 — Essential fresh-conversation recall | **NOT TESTED** | 2026-12-12T14:51:00 | No save/recall tool traces or Cosmos verification |
| G3 — Intelligent reconciliation | **NOT TESTED** | 2026-12-12T14:51:00 | No extraction/provenance/version/ambiguity tests |
| G4 — Adaptive approved reuse | **NOT TESTED** | 2026-12-12T14:51:00 | No held-out evaluation, trusted approval or PA-1050 reuse |
| G5 — reset/rehearsal/cleanup | **NOT TESTED** | 2026-12-12T14:51:00 | No seeded demo, full playground rehearsal or teardown execution |

## G0 prerequisite results

| Check | Result | Sanitized evidence |
|-------|--------|--------------------|
| Bootstrap and scope | PASS | `SQUAD_BOOTSTRAP_BARE_BONES.md` read fully, plus kickoff/README/ignore rules; no other-track edits |
| Squad runtime handshake | PASS | `squad_state_health`: CLI/SDK/bridge 2.0.0, orphan backend, `StateBackendStorageAdapter`, expected team root |
| Confirmed roster/casting | PASS | Nine active members and five specialist charters. SDK atomic pair commit revision **2**, transaction **d96b7457-b075-4439-aadc-a583e320eee3**; consistent commit marker |
| Team/routing/backend health | PASS | `squad health --json`: team valid (9), 9 valid registry charters, 9 routing rules/known agents, orphan reachable; env-vars SKIP because none declared |
| Local executables | PASS inventory, not runtime compatibility | Azure CLI **2.94.1**, Terraform **1.13.5**, Python **3.12.10**, Node **26.13.0**, Functions Core Tools **4.0.6518** |
| Functions MCP local baseline | **PASS after remediation** | Original 4.0.6518 is below the official self-hosted sample's **4.5.0+** minimum (and below the extension baseline). Isolated **4.17.0**, Valid binary signature; actual custom-handler profile hosted stateless MCP and scoped checks through Functions |
| Foundry skill dependencies | PASS | Required installed dependency script returned “Dependencies are ready: azd and the microsoft.foundry and azure.ai.evaluations extensions are ready.” No package installation |
| Azure CLI sign-in/token acquisition | PASS | Enabled default subscription; ARM access token acquisition returned Bearer with expiry **2026-12-12 15:46:17**. Only expiry/type queried; no token/key output |
| Subscription RBAC | PASS management prerequisite | Signed-in principal resolved in memory; inherited **Owner**. Subscription permissions GET returned actions `["*"]`, no excluded actions. Future demo project data-plane access NOT TESTED |
| Resource providers | **PASS after remediation** | CognitiveServices, Web, Storage, ManagedIdentity, Authorization, Insights and OperationalInsights Registered; **Microsoft.DocumentDB Registered** at 14:55:49; documented self-hosted sample dependency **Microsoft.App Registered** at 15:11:26. No Container App created |
| New Foundry resource APIs | PASS read-only API support | Official stable 2026-11-01 account/project references; live provider metadata includes West US 3 and those versions; account GET/project collection GET accepted version |
| Existing resource suitability | NOT TESTED for this demo | One unrelated AIServices account and one succeeded West US 3 project observed; account has project management enabled and public access **Disabled**. Not modified, reused or claimed as this deployment |
| Prompt Agent playground + public remote MCP | PASS documentary support; **NOT TESTED live** | Official Functions integration explicitly describes the **new** Foundry Build/Playground MCP connection and supported auth options; no browser or remote tool execution |
| Basic platform state separation | PASS documentary support | Official Basic setup uses platform-managed storage; application Cosmos and Function host Storage are separate; no customer Search/capability host needed |
| West US 3 service/model compatibility | PASS catalog/documentary support | Live gpt-4.1-mini 2025-04-14 catalog: agentsV2/responses/chatCompletion true, Standard SKU; official agents/MCP regional matrix includes West US 3 |
| West US 3 model quota | PASS point-in-time read | `OpenAI.Standard.gpt4.1-mini`: used **0**, limit **5000**, unit **Count**. GlobalStandard also returned 0/16000 but is **not selected** |
| West US 3 exact model capacity | PASS point-in-time read; allocation NOT TESTED | Capacity API 2026-11-01 returned Standard gpt-4.1-mini 2025-04-14, location westus3, **availableCapacity 5000** |
| West US 3 Functions plan/runtime | PASS catalog support; deployment NOT TESTED | Flex location list includes westus3; runtime list includes Python 3.12, FC1 and 512/2048/4096 MB options |
| Agent-distinguishable auth/scopes | **PASS support + local transport; remote G1 NOT TESTED** | Official RemoteTool/CustomKeys connection schema supports both headers; actual local Functions proxy preserved scoped credential, separate phase routes/tool discovery and run/case denials. Deployed host-key authentication and playground connection injection still require G1 traces |
| New Foundry SDK | **PASS after remediation** | Global 1.1.0b4 failed PromptAgentDefinition import. Isolated **azure-ai-projects 2.12.0 / azure-identity 1.27.1** imported new models and serialized exact PromptAgentDefinition/MCPTool/project_connection_id/nonempty allowed_tools/approval fields; global SDK unchanged |
| Azure MCP Foundry management discovery | FAIL tool credential path; CLI fallback PASS | Discovery reported `ChainedTokenCredential` failure; AzureCliCredential and InteractiveBrowserCredential tasks canceled. Subsequent supported CLI ARM reads succeeded; Azure CLI login was not unavailable |
| Dedicated demo Foundry/model after Terraform apply | PASS resource read-back, not inference | 15:48:52: new AIServices/project-management/public Enabled account Succeeded in westus3; Standard gpt-4.1-mini 2025-04-14 deployment Succeeded, capacity 10 |
| Required public dependency network access | **FAIL this environment** | 15:47:09: Cosmos and Storage Succeeded but publicNetworkAccess Disabled; Storage defaultAction Allow does not override Disabled |
| Inherited governance attribution | **PASS live evidence of blocker** | 15:48:31: Succeeded Modify activity events name management-group MCAPSGovDeployPolicies, CosmosDB_PublicNetwork_Modify and StorageAccount_PublicNetwork_Modify, each changing its publicNetworkAccess alias |

**Gate interpretation:** bootstrap G0 confirms **current platform support and prerequisites**; bootstrap G1 owns **Terraform deployment and authenticated playground → MCP → Cosmos read/write**. Local proofs are labeled local. Missing integration alone did not invalidate the earlier platform-support PASS. Actual deployed network settings and inherited Modify evidence now demonstrate an **environment prerequisite incompatibility**, so current G0 is FAIL without calling the documented platform unsupported. Infrastructure success alone is not G1 connectivity; G1-G5 remain NOT TESTED.

## Commands actually used

Executed in PowerShell at the repository root. Values with angle brackets below describe sanitized in-memory values, not literal commands that were run.
No `.env` files were read. During **Cycle 1**, no provider registration or installation was executed. During either cycle, no `az login`, application resource PUT, `terraform apply`, `squad upgrade`, state checkout, git notes or git commit was executed. Cycle 2's registrations and isolated installations are recorded below.

```powershell
git --no-pager status --short
Get-Command squad,az,terraform,python,node,func -ErrorAction SilentlyContinue
squad --help
$v = az version -o json | ConvertFrom-Json
$v.'azure-cli'
terraform version -json | ConvertFrom-Json | Select-Object terraform_version
python --version
node --version
func --version
az account show --query '{state:state,isDefault:isDefault}' -o json
az account get-access-token --resource https://management.azure.com/ `
  --query '{expiresOn:expiresOn,tokenType:tokenType}' -o json

$s = az account show --query id -o tsv
$u = az ad signed-in-user show --query id -o tsv
# Role assignments were parsed in memory; output showed role and scope level only.
az role assignment list --assignee $u --include-groups --include-inherited `
  --scope "/subscriptions/$s" -o json
az rest --method get `
  --url "https://management.azure.com/subscriptions/$s/providers/Microsoft.Authorization/permissions?api-version=2022-04-01" `
  --query 'value[].{actions:actions,notActions:notActions}' -o json

# Each required provider was queried; only metadata/registration was recorded.
az provider show -n Microsoft.CognitiveServices -o json
az provider show -n Microsoft.Web -o json
az provider show -n Microsoft.DocumentDB -o json
az provider show -n Microsoft.Storage -o json
az provider show -n Microsoft.ManagedIdentity -o json
az provider show -n Microsoft.Authorization -o json
az provider show -n Microsoft.Insights -o json
az provider show -n Microsoft.OperationalInsights -o json

az cognitiveservices model list --location westus3 `
  --query "[?model.name=='gpt-4.1-mini'].{name:model.name,version:model.version,capabilities:model.capabilities,skus:model.skus[].{name:name,usageName:usageName,capacity:capacity}}" -o json
az cognitiveservices usage list --location westus3 `
  --query "[?name.value=='OpenAI.Standard.gpt4.1-mini' || name.value=='OpenAI.GlobalStandard.gpt4.1-mini'].{model:name.value,used:currentValue,limit:limit,unit:unit}" -o json
az rest --method get `
  --url "https://management.azure.com/subscriptions/$s/providers/Microsoft.CognitiveServices/locations/westus3/usages?api-version=2023-05-01" `
  --query "value[?name.value=='OpenAI.Standard.gpt4.1-mini'].{model:name.value,used:currentValue,limit:limit,unit:unit}" -o json

# az.cmd loses ampersand URL arguments on this machine; its bundled Python worked.
$cliPython = Join-Path (Split-Path (Get-Command az).Source) '..\python.exe'
$url = "https://management.azure.com/subscriptions/$s/providers/Microsoft.CognitiveServices/locations/westus3/modelCapacities?api-version=2026-11-01&modelFormat=OpenAI&modelName=gpt-4.1-mini&modelVersion=2025-04-14"
$c = & $cliPython -IBm azure.cli rest --method get --url $url -o json | ConvertFrom-Json
# Only exact Standard SKU/model/version/location/capacity fields were displayed.

az functionapp list-flexconsumption-locations -o json
az functionapp list-flexconsumption-runtimes --location westus3 --runtime python -o json
az cognitiveservices account list -o json
# Existing account IDs were held in memory; these GETs were parsed/summarized.
az rest --method get --url "https://management.azure.com<existing-account-id>?api-version=2026-11-01" -o json
az rest --method get --url "https://management.azure.com<existing-account-id>/projects?api-version=2026-11-01" -o json
az cognitiveservices account deployment list --name '<existing-account-name>' `
  --resource-group '<existing-resource-group>' -o json
squad health --json
squad doctor
git ls-files --eol .squad\casting\policy.json
```

The Foundry dependency script was invoked from the loaded skill's installed `scripts\check-and-setup-dependencies.ps1`; its personal installation path is not retained here.
Tool calls: governed `squad_state_health`, `squad_state_read("decisions.md")`, Azure MCP `foundry` discovery (`learn: true`) and official Microsoft documentation search/fetch.
Official evidence URLs, publication updates and exact version decisions are in [DECISIONS.md](DECISIONS.md).

## Casting initialization and supporting checks

The installed standalone Squad 2.0.0 bundles `@bradygaster/squad-sdk` and exports `./casting`. Its documented type declarations were inspected; no package installation or upgrade was needed.
An inline Node module loaded that export's entry from the installed package and:

1. Parsed the real `## Members` table and asserted exact nine IDs, active status and existing charter paths.
2. Confirmed the SDK specialist parser returns the expected **five specialists** (it deliberately excludes built-ins).
3. Acquired `acquireCastingRegistryLock`; read with `prepareCastingRegistryPairLocked`.
4. Built canonical records using `reconcileAgentProvenanceRegistry`; added a confirmed casting snapshot to casting history, not runtime history.
5. Cleared old outgoing transaction IDs and aligned history revision with registry revision; called `validateCastingRegistryPairForCommit`.
6. Called **`commitCastingRegistryPair`**, never standalone registry/history writes.
7. Re-read using `readCastingRegistryPair`; asserted transaction equality, complete provenance parsing and exact nine registry IDs.

Initial preflight attempts correctly rejected an assertion that the specialist-only parser included built-ins and a stale outgoing history revision; **neither wrote the pair**. Corrected initialization succeeded once at revision 2. `squad health --json` then passed all applicable checks.

`squad doctor` found an **existing unrelated line-ending failure**: `.squad\casting\policy.json` is `i/lf w/crlf` despite `eol=lf`. The file was already CRLF before edits and was left unchanged. Doctor otherwise reported the orphan bridge/state checks passed; archive checks are not applicable to orphan state. This is not a casting/roster failure and not a platform PASS.

Final inline assertions inspected the persistent registry/history/commit-marker SHA-256 hashes, matching transaction/revision, exact nine IDs, five charter sections, unchanged orphan configuration and G0-G5 verdicts. Tampering with the actual registry bytes or marker generation was rejected by `validateCastingRegistryPairRaw`. All assertions **PASS**. `git diff --check` passed; only Git's team.md LF→CRLF advisory appeared. A focused changed-file credential/PII scan passed for all **13** deliverables, without reading `.env`. Repeated `squad health --json` passed.

The architecture decision was written and re-read through governed `squad_decide`/`squad_state_read`; the returned inbox key exists only in the orphan backend, not the working tree. The runtime health handshake remained PASS. No runtime history, identity, memory, audit or logging files were manually written.

## Cycle 2 — actionable remediation and actual local checks

### Registration

```powershell
az provider register --namespace Microsoft.DocumentDB --wait
az provider show -n Microsoft.DocumentDB --query '{provider:namespace,registration:registrationState}' -o json
# Official Python self-hosted sample documents Microsoft.App registration.
az provider show -n Microsoft.App --query '{provider:namespace,registration:registrationState}' -o json
az provider register --namespace Microsoft.App --wait
az provider show -n Microsoft.App --query '{provider:namespace,registration:registrationState}' -o json
```

Both read-backs **Registered**. These are subscription provider operations, **not application-resource deployments**. Exact Standard model quota/capacity were refreshed at **15:09:56** and remained **0/5000 Count**, **availableCapacity=5000**, West US 3, gpt-4.1-mini 2025-04-14. No region/SKU changed.

### Current tooling without global security/trust changes

Old executable: Chocolatey `func` reported **4.0.6518**; Chocolatey package bookkeeping listed 4.0.6821. The official self-hosted sample requires **4.5.0+**. Current npm/WinGet listings offered **4.17.0**.

```powershell
choco upgrade azure-functions-core-tools --version=4.17.0 --yes --no-progress --limit-output
```

The non-elevated update hit **Access denied** on protected Chocolatey files and was stopped. No elevation, ACL/trust changes or user-file deletion was attempted; the original executable was checked afterward and still returned **4.0.6518**.

Supported isolated fallback, now persistent but ignored:

```powershell
npm install --prefix .tools\functions-core-tools --no-save --package-lock=false azure-functions-core-tools@4.17.0 --quiet
node .tools\functions-core-tools\node_modules\azure-functions-core-tools\lib\install.js
$bin = Join-Path (Get-Location) '.tools\functions-core-tools\node_modules\azure-functions-core-tools\bin'
$zip = Join-Path $bin 'Azure.Functions.Cli.win-x64.4.17.0.zip'
Expand-Archive -LiteralPath $zip -DestinationPath $bin -Force
& "$bin\func.exe" --version
Get-AuthenticodeSignature "$bin\func.exe" | Select-Object Status
```

npm did not auto-run the package installer; its package-local setup downloaded the official Microsoft CDN archive but did not complete extraction. Explicit native extraction resolved that. Binary **4.17.0**, Authenticode **Valid**. Download archive removed; no global PATH/security/trust settings changed. `.gitignore` now excludes `.tools/` so installed validation dependencies cannot be committed.

Actual new-agent SDK validation first failed:

```powershell
python -c "from azure.ai.projects.models import PromptAgentDefinition"
```

The global **azure-ai-projects 1.1.0b4** does not expose the new PromptAgentDefinition. After that concrete failure:

```powershell
python -m pip install --target .tools\foundry-sdk --quiet 'azure-ai-projects==2.12.0' azure-identity
$env:PYTHONPATH = Join-Path (Get-Location) '.tools\foundry-sdk'
# Inline Python imported AIProjectClient, PromptAgentDefinition and MCPTool,
# then asserted serialized kind/model/project_connection_id/allowed_tools/approval.
```

Isolated SDK **2.12.0**, identity **1.27.1**: imports/serialization **PASS**. pip warned about unrelated global packages' incompatible requirements; installation was target-local, and global **1.1.0b4** was checked afterward and remains unchanged. Existing global **mcp 1.30.0** was already usable and was not upgraded.

### Local Functions hosting and scoped MCP proof

A disposable `.tools\g0-mcp-probe` used the official `configurationProfile=mcp-custom-handler`, Python custom handler, stateless official **mcp 1.30.0**, JSON Streamable HTTP, three distinct route/app instances and nonsecret **local-only probe credentials**. It contained only `g0_ping`/`g0_phase2` transport probes, **not application memory logic or fixtures**.

```powershell
$func = Join-Path (Get-Location) '.tools\functions-core-tools\node_modules\azure-functions-core-tools\bin\func.exe'
$env:FUNCTIONS_CORE_TOOLS_TELEMETRY_OPTOUT = '1'
Set-Location .tools\g0-mcp-probe
& $func start --port 7089 --address 127.0.0.1 --timeout 60
```

Readiness **HTTP 200** on `127.0.0.1:7089`. An inline `httpx` runner sent JSON-RPC `initialize`, `tools/list` and `tools/call` through the **actual Functions host**, not directly to Python:

| Actual local assertion | Outcome |
|------------------------|---------|
| Phase 1/2/3 matching scope header → initialize | PASS, HTTP 200 |
| Phase 1 lists only g0_ping; phases 2/3 include g0_phase2 | PASS |
| Matching route/key/run/case → tool result includes exact synthetic run and PA-1042 | PASS |
| Missing scope credential | PASS denial, HTTP 403 |
| Phase 1 credential on Phase 2 route | PASS denial, HTTP 403 |
| Phase 1 invoking Phase 2-only tool | PASS denial, HTTP 403 |
| Wrong demoRunId or unauthorized case PA-1050 | PASS denial, HTTP 403 |

This proves current Functions custom-handler support, original scope-header forwarding, separate tool discovery and middleware scopes **locally**. Core Tools' deployed host-key pipeline, real secrets, Azure HTTPS endpoint, Foundry playground, model inference and Cosmos access were **not tested**. Those are explicitly **G1**. No global authentication setting was changed.

The helper was stopped. A surviving owned Functions child was identified by its exact probe command/port and stopped with its recorded PID plus descendants; the disposable probe directory was then removed. Persistent `.tools` contains only installed validation tooling/SDK. No background helper remains intentionally running.

The official **2026-11-01** project connection schema was fetched and confirms `category=RemoteTool`, `authType=CustomKeys`, `credentials.keys` with multiple headers. The current SDK successfully serialized `kind=prompt`, model `pa-memory-model`, matching `project_connection_id`, nonempty `allowed_tools` and `require_approval=always`. DECISIONS contains the exact resource/API/runtime/auth/route/model contract and minimal G1 owner handoff.

Final Cycle 2 supporting checks at **2026-12-12T15:16:12-05:00**: revised gate assertions, credential/PII scan of all **14** source deliverables, ignored-tooling/probe-removal assertions **PASS**; `squad health --json` **PASS**; `git diff --check` **PASS** with only LF→CRLF advisories. Loopback ports 7089/8089 had **zero listening probe processes**. The superseding G0 decision was written and re-read through governed state tools; no runtime state filesystem writes occurred.

## Architect post-apply governance reassessment — current release hold

Independent read-only checks completed **2026-12-12T15:48:52-05:00**. The dedicated demo's new Foundry account and exact regional model deployment are Succeeded. Application Cosmos and Functions Storage are also Succeeded, but both have `publicNetworkAccess=Disabled`.

Actual commands used (resource values below are sanitized placeholders resolved from the handoff in memory):

```powershell
az cosmosdb show --resource-group '<demo-rg>' --name '<demo-cosmos>' `
  --query '{publicNetworkAccess:publicNetworkAccess,provisioningState:provisioningState,locations:locations[].locationName,isVirtualNetworkFilterEnabled:isVirtualNetworkFilterEnabled}' -o json
az storage account show --resource-group '<demo-rg>' --name '<demo-storage>' `
  --query '{publicNetworkAccess:publicNetworkAccess,provisioningState:provisioningState,location:location,defaultAction:networkRuleSet.defaultAction}' -o json
az cognitiveservices account deployment show --resource-group '<demo-rg>' `
  --name '<demo-foundry>' --deployment-name pa-memory-model `
  --query '{state:properties.provisioningState,model:properties.model.name,version:properties.model.version,sku:sku.name,capacity:sku.capacity}' -o json
az cognitiveservices account show --resource-group '<demo-rg>' --name '<demo-foundry>' `
  --query '{kind:kind,location:location,publicNetworkAccess:properties.publicNetworkAccess,allowProjectManagement:properties.allowProjectManagement,provisioningState:properties.provisioningState}' -o json

$s = az account show --query id -o tsv
az policy assignment list --scope "/subscriptions/$s/resourceGroups/<demo-rg>" `
  --disable-scope-strict-match -o json
# Resource IDs were resolved in memory; no private identifiers recorded.
az policy state list --resource '<demo-resource-id>' --all -o json
$events = az monitor activity-log list --resource-group '<demo-rg>' --offset 1h -o json | ConvertFrom-Json
# Filter Succeeded Microsoft.Authorization/policies/modify/action events.
# Parse properties.policies in memory; output only timestamp, resource type,
# definition/assignment names, effect, scope level and modified aliases.
```

Assignment/state queries returned no entries; this is not absence evidence. Actual ARM activity events independently establish **management-group** assignment `MCAPSGovDeployPolicies`, definition `CosmosDB_PublicNetwork_Modify` at **20:39:58.1057449Z** and `StorageAccount_PublicNetwork_Modify` at **20:39:58.1795715Z**, effect **modify**, status **Succeeded**. Each event records `AddOrReplace` of its corresponding `publicNetworkAccess` alias. Current GETs confirm Disabled. [Official Modify semantics](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-modify) explain successful creation with changed request properties.

Architect's first Function app CLI query returned null selected host-state/public fields and does **not** prove host readiness; Terraform's separate successful read-back is recorded in its section. The handoff reports `package_ready=false`; Architect executed neither Azure host-key delivery nor Cosmos data-plane access nor the playground.

**Current outcome:** G0 FAIL for the mandatory public architecture in this environment; G1-G5 NOT TESTED. Governance authority and Architect own an authorized compliant remedy/reassessment; Terraform re-verifies effective settings afterward. No exemption, policy bypass, API-version evasion, subscription/region switch or excluded private networking was attempted. This is not a rejection of Terraform's successful apply.

Dedicated resources remain retained and **billable**. Coordinator must choose authorized retention or Terraform teardown; Architect did not destroy resources. See DECISIONS Section 8 for owner actions and the preserved transport/auth/API/model contract.

Supporting checks at **2026-12-12T15:52:42-05:00**: inline assertions inspected all six current gate rows, exact policy names/event timestamps, package boundary, billable-resource notices, local Markdown link targets and unchanged orphan configuration: **PASS**. Credential/PII scan of the three revised documents **PASS**; `git diff --check` **PASS** with existing LF→CRLF advisories only. The superseding governance decision was written and re-read through governed tools; state health confirms 2.0.0, orphan, `StateBackendStorageAdapter`. No mutable state filesystem writes occurred.

## Required next verification, not executed

Owners and the exact G1 contract are in DECISIONS. Release is now held on governance resolution. Tester must capture afterward:

- Entra-authenticated new Foundry playground → each scoped connection → authenticated Functions tool discovery/call; deny missing keys, wrong phase/route, expired credential and cross-run/case scopes with no Cosmos mutation.
- Dedicated project data-plane RBAC and model inference; model allocation itself is now verified, not evidence from the unrelated network-disabled account.
- G1 actual application Cosmos read/write and ETag/history evidence before G2-G5 claims.

Architect created no empty application/infra/test placeholders. Static team configuration and architecture/validation documentation remain the Architect deliverables; Terraform's independent infra/scripts work is preserved.

## G1 infrastructure execution — Terraform owner, December 12

This is **actual Azure provisioning evidence**, superseding the historical
“no infrastructure” description for this later dispatch, **not a gate PASS**.
At this infrastructure dispatch's start, G0 was architect PASS; the subsequent
Architect governance reassessment below changes current G0 to FAIL. G1 remains **NOT TESTED** until tester proves the
authenticated playground → MCP → application Cosmos trace. G2-G5 verdicts
and evidence are unchanged.

### Executed source, validation and apply

- Fully read bootstrap, architecture/validation/README/ignore/own charter;
  no `.env` reads. Governed orphan-state health and decision tools used, no
  mutable Squad-state filesystem writes.
- Persisted `infra\` with Terraform **1.13.5**, AzureRM **5.16.0**, AzAPI
  **2.14.0**, exact documented APIs; signed providers installed and
  `.terraform.lock.hcl` persisted. AzureRM only handles resource group and
  dynamic operator identity; AzAPI avoids exported Storage/Cosmos keys.
- `terraform fmt`, `init -input=false`, `validate`, saved `plan` succeeded.
  Plan scope reviewed: **21 managed resources**, dedicated group only,
  allowlisted types, West US 3, no unrelated updates/deletions.
- Protected local `infra\` state/plan/artifact ACLs to current Windows account
  and SYSTEM; excluded backend, plans, settings, packages and handoff artifacts
  from Git. No host/scoped/account keys were generated or retrieved.
- **15:31:39 -05:00:** exact Standard quota **0/5000 Count**, regional
  gpt-4.1-mini 2025-04-14 capacity **5000**. Deploy wrapper refreshed the same
  exact quota/capacity immediately before each apply; no SKU/region fallback.
- First actual apply created the new account/model/Cosmos/database/three
  containers/Storage/plan/workspace/Insights/group. Two actionable errors:
  project **409 RequestConflict** (“Another operation is in progress” on its
  parent account), and Azure-created `blobServices/default` already exists.
  Fixed with shared account `locks` for model/project and supported
  `azapi_update_resource` for the new Storage's automatic default service.
  No unrelated resource was imported, changed or repurposed.
- Second actual apply **succeeded**, completed the child project, deployment
  container, public Linux Function and all scoped roles. Live activity log
  records Function write at **15:40:26**, final Cosmos SQL data-role write
  at **15:40:59 -05:00**.
- Installed azure-validate recipe was attempted; its PowerShell `$Args`
  collision invoked Terraform with no subcommand. Equivalent commands ran
  directly through the checked-in wrapper, with actual results recorded in
  ignored `.azure\deployment-plan.md`; mandatory validation workflow completed.
  Initial `state list` before any apply correctly reported no local state;
  after apply, state contains all dedicated managed resources.

### Named, nonsecret live handoff

Resource group: **rg-pa-memory-demo-wus3**, every customer root/child resource
read back in **West US 3**. Model/SQL/role/Blob children inherit their parents'
region rather than returning an independent location.

| Resource | Live name / contract | Read-back |
|---|---|---|
| Foundry account | `ai-pa-memory-a7d6efcb`, AIServices S0, project management enabled | Succeeded |
| Basic project | `pa-memory-project`; no customer capability host/Search/BYO platform state | Succeeded |
| Model | `pa-memory-model`, Standard gpt-4.1-mini 2025-04-14, capacity 10 | Succeeded |
| Function / plan | `func-pa-memory-a7d6efcb` / `plan-pa-memory-a7d6efcb`, Linux FC1 Python 3.12, 2 GB, max 2, zero always-ready | Running; public HTTPS enabled |
| Host/deployment Storage | `stpamema7d6efcb`, Standard LRS, `deployment` Blob container, system-assigned identity | Succeeded; shared-key/public-blob auth disabled |
| Application Cosmos | `cos-pa-memory-a7d6efcb`, single region, `pa_memory` DB; `case_memories`, `memory_history`, `procedures`, `/demoRunId` partition | Succeeded; local auth disabled; shared 400 RU/s, account cap 400 |
| Workspace / Insights | `log-pa-memory-a7d6efcb` / `appi-pa-memory-a7d6efcb` | 30-day retention; workspace daily cap 0.1 GB; AAD telemetry |

Project endpoint:
`https://ai-pa-memory-a7d6efcb.services.ai.azure.com/api/projects/pa-memory-project`.
Function endpoint: `https://func-pa-memory-a7d6efcb.azurewebsites.net`.
Cosmos endpoint: `https://cos-pa-memory-a7d6efcb.documents.azure.com:443/`.
These are provisioned endpoints, **not confirmed MCP responses**.
Full resource IDs, Function service-principal ID and endpoints are in ignored
**infra\artifacts\handoff.json**; no personally identifying operator names or
credentials are in committed files.

**15:47:42 -05:00**, `scripts\verify-infra.ps1` actual pinned ARM/role readbacks:
resource/runtime/model contract **PASS**, model allocation **PASS**, scoped
identity roles **PASS**. Function identity has Storage Blob Data Owner only on
the dedicated host Storage and Monitoring Metrics Publisher only on Insights.
Cosmos SQL built-in Data Contributor is scoped **only to `/dbs/pa_memory`**.
Operator Foundry User / Project Manager grants target only the new project.
No agent gets application Cosmos permission. Assertions include Cosmos local
auth, single region/throughput cap, container partition keys and HTTPS/runtime/
deployment identity. Nonsecret verification artifact persists separately.

### Actual blocker: inherited public-network modify policies

Terraform's requested `publicNetworkAccess=Enabled` was overridden on **both
new Storage and Cosmos** by inherited management-group governance:

- Assignment/initiative **MCAPSGovDeployPolicies**, enforcement **Default**.
- Definition **StorageAccount_PublicNetwork_Modify**; reference
  **StorageAccountPublicNetworkModify**.
- Definition **CosmosDB_PublicNetwork_Modify**; reference
  **CosmosDBPublicNetworkModify**.
- **15:39:58 -05:00** activity-log `category=Policy`,
  `Microsoft.Authorization/policies/modify/action` on both dedicated accounts
  names the precise `publicNetworkAccess` AddOrReplace field, assignment and
  policy references. Live GETs confirm **Disabled**; Function is **Enabled**.

This is not an API-schema, quota, SKU, RBAC or nonexistent-infrastructure
failure. The public Function cannot reach those dependencies without changing
the approved network contract. **No policy exemption/edit, older API bypass,
NSP/private endpoint/VNet, region/SKU change or unrelated-resource change was
attempted.** Architect/coordinator must obtain an authorized governance
resolution or explicitly revise the contract; no claimed secure workaround.
The deployment wrapper now refuses another apply against known disabled
dependencies rather than fighting policy. Verifier fails clearly on the
blocker while retaining the actual successful provisioning evidence.

Initial repeat plan returned exit **2**, **0 additions / 3 updates /
0 destroys**: two enforced network drifts and downstream Function settings
temporarily unknown because they referenced changing endpoint outputs.
Stable standard endpoints (already verified live) and Cosmos location
normalization remove that unrelated downstream drift; final repeat-plan
evidence below must still expose the **two real network policy drifts**.
They are deliberately not hidden with `ignore_changes`.
An unpackaged `/mcp/phase1` HTTPS GET timed out at 30 seconds; no host-key or
MCP readiness claim follows. No production package or agent/connection exists
from this infrastructure dispatch.

### Teardown and package-owner contract

`scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3` **PASS rehearsal**:
saved a protected ignored destroy plan, asserted every managed ID is inside
the named group's active subscription and checked workload tag/region.
**No resources deleted**; subsequent `az group exists` returned **true**.
Cleanup execution/full playground rehearsal remains G5 **NOT TESTED**.
Actual destruction requires the explicit later `-Destroy` switch.
Retained resources remain billable; estimate/cost assumptions and all exact
package publication and in-memory host-key retrieval commands are in
**infra\README.md**. No API/host/scope credential was retrieved by Terraform.

MCP owner must provide `configurationProfile=mcp-custom-handler`,
`defaultAuthorizationLevel=function`, Python handler/dependencies and three
phase routes. Runtime already has the preview flag, PYTHONPATH, identity-based
Storage, COSMOS_ENDPOINT/COSMOS_DATABASE and AAD telemetry. Agent-demo owns
secure in-memory connection injection of both `x-functions-key` and independently
scoped `x-memory-scope-key`; Terraform never manages those credential values.
The governance blocker must be resolved before claiming remote integration.

### Final infrastructure checks — 15:51:51 -05:00

- Final `fmt -check` and `validate` **PASS**. Saved repeat plan **PASS as a
  plan**, with exactly **two in-place policy-only updates** (Storage/Cosmos
  Disabled → requested Enabled), **zero adds/deletes**, no downstream Function
  changes. This is explicitly **not zero drift**; no further apply was executed.
- Dedicated live inventory contains only permitted resources; collection
  readbacks confirm **one new project and one model deployment**. Direct role
  readback confirms **Foundry User** and **Foundry Project Manager** on the new
  project only.
- All three PowerShell scripts AST-parse **PASS**. Negative teardown test
  rejects an unrelated resource-group name before mutation. Re-apply negative
  test **PASS**: wrapper stops at known governance blocker without Azure writes.
- Local state/plans/provider directory/handoff/verification are ignored;
  provider lock file is not ignored. Focused new Terraform/script credential
  scan and `git diff --check` **PASS** (only Git LF/CRLF advisories).
- Safe teardown rehearsal **PASS**, resources deliberately retained. No
  commit/push, rollback, policy change or unrelated-user-file cleanup performed.

## Actual authorized cleanup — PASS, independent of G5

**User explicitly authorized teardown at 16:53 -05:00 on December 12, 2026.**
This later execution supersedes all earlier descriptions of retained/billable
active resources and rehearsal-only cleanup. It does not alter the verdicts:
**G0 FAIL for the environment policy prerequisite; G1-G5 NOT TESTED**.
G5 includes reset/full playground rehearsal, which was never executed.

### Executed commands and exact scope

```powershell
az account show --query '{id:id,state:state}' -o json
terraform '-chdir=infra' workspace show
terraform '-chdir=infra' state list
az resource list -g rg-pa-memory-demo-wus3 -o json
.\scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3 -Destroy
# Script performs:
terraform '-chdir=infra' plan -destroy -input=false -no-color '-out=teardown.tfplan'
terraform '-chdir=infra' show -json 'teardown.tfplan'
terraform '-chdir=infra' apply -input=false -no-color 'teardown.tfplan'
az group exists --name rg-pa-memory-demo-wus3 -o tsv
terraform '-chdir=infra' state list
```

The script verified Enabled authenticated subscription, **default** workspace,
the exact state handoff group/subscription, live `workload=pa-memory-demo` tag
and West US 3. Before executing destruction it inspected **every** saved-plan
managed resource ID: each was equal to the exact dedicated group ID or inside
that group's path; **21 deletes, zero creates/updates**, no unrelated scopes.
Applying the scope-inspected saved **destroy** plan is the noninteractive
Terraform destruction; it is safer than generating a different plan during
execution. No broad resource-group fallback or source/state deletion was used.

### Verified deletion

- Terraform completed successfully: **0 added, 0 changed, 21 destroyed**.
  The Cosmos account delete took **8m22s**, then group delete **31s**.
  No failed deletion or remaining active resource was left behind.
- **17:05:59 -05:00:** script independently checked `az group exists=false`
  and successful `terraform state list` with **zero entries**, then persisted
  ignored `infra\artifacts\cleanup.json` with actual **cleanup PASS**.
- **17:07:06 -05:00:** independent ARM GETs using the verified API pins returned
  **HTTP 404 for all nine checked active IDs**: Foundry account, Basic project,
  model deployment, Function, Cosmos account, application DB, Storage,
  workspace and Insights. Group absence and empty state also rechecked PASS.
  Function plan, Blob/SQL children and role assignments were deleted in the
  saved Terraform plan and cannot remain as active resources in the absent group.
- Activity log corroborates **model delete Succeeded at 21:56:21.5867973Z**,
  **Foundry account delete Succeeded at 21:57:09.6931599Z**, and
  **Cosmos account delete Succeeded at 22:05:23.1732112Z**.
  Resource-group activity was Accepted while logs propagated; direct group
  absence, empty state and Terraform's completed deletion are the final proof.
- A concurrent mid-delete `state list` hit the provider's temporary state-file
  lock. No force-unlock/process stop/state editing was attempted; after Terraform
  completed, state inspection succeeded and returned empty.

Nonsecret preserved evidence:
`infra\artifacts\cleanup.json`,
`cleanup-plan-scope.json`,
`cleanup-resource-checks.json`,
`cleanup-residuals.json`.
Original `handoff.json` is retained as a **historical removed-resource handoff**,
not a live endpoint contract. Source, `terraform.tfstate`,
`terraform.tfstate.backup`, provider lock and saved plans remain on disk.
No credentials, Git state, unrelated resources or source files were deleted.

### Residual soft deletion and cost caveats

Read-only filtered queries:

```powershell
az cognitiveservices account list-deleted `
  --query "[?name=='ai-pa-memory-a7d6efcb'].{name:name,location:location,deletionDate:properties.deletionDate,scheduledPurgeDate:properties.scheduledPurgeDate}" -o json
az monitor log-analytics workspace list-deleted-workspaces `
  --query "[?name=='log-pa-memory-a7d6efcb'].{name:name,location:location}" -o json
```

- Foundry's **soft-deleted service record**, not an active account/model,
  remains for `ai-pa-memory-a7d6efcb`: deleted
  **2026-12-12T21:57:08.350062Z**, scheduled purge
  **2026-12-14T21:57:08.350062Z**. No purge/recovery was attempted.
- Workspace `log-pa-memory-a7d6efcb` has a **soft-deleted service record**.
  [Official workspace documentation](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/delete-workspace)
  specifies the **14-day recovery window**, after which retained platform data
  cleanup follows service retention policy. No permanent purge was performed.
- [Foundry deletion documentation](https://learn.microsoft.com/en-us/azure/ai-services/recover-purge-resources)
  warns that provisioned deployments can remain chargeable until purge.
  This demo used **Standard, not provisioned throughput**, and Terraform
  explicitly deleted its model **before** deleting the account.
- No active demo account/throughput/app/model remains to accrue normal active
  resource usage. Already incurred consumption is payable; deletion is **not**
  a refund or a verified final invoice. At the earlier illustrative Cosmos
  price, roughly 1.5 hours × 400 RU/s is about **$0.05**, plus any storage,
  logs, compute, platform consumption or tax. Review final Cost Management
  billing and service-retention terms; no claim of zero total cost.

No policy modification/exemption, private networking, region/subscription
switch, restoration or unrelated-resource change was performed.

Final cleanup checks **17:10:13 -05:00 PASS**: unchanged current G0 FAIL /
G1-G5 NOT TESTED rows; cleanup evidence and preserved source/state artifacts;
local documentation links; focused documentation credential/PII scan;
teardown PowerShell AST parse; Terraform fmt/validate; repeated group absence
and empty state; ignored cleanup artifacts; `git diff --check`.
