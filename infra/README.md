# Dedicated infrastructure and handoff

## Current lifecycle — removed December 12, 2026

**Cleanup PASS**, completed **17:05:59 -05:00**, independently verified
**17:07:06 -05:00**: the user-authorized scoped Terraform teardown destroyed
**21 managed resources**; `rg-pa-memory-demo-wus3` is absent, Terraform state
is empty, and all nine checked active account/project/model/Function/Cosmos/
DB/Storage/workspace/Insights IDs return **HTTP 404**. No active demo resource
remains. Source, state/backup, provider lock, saved plans and historical
`artifacts\handoff.json` are preserved, not erased. Endpoints in that handoff
are **historical and removed**, not services available for package publication.
Ignored `artifacts\cleanup.json`, `cleanup-resource-checks.json`,
`cleanup-residuals.json` and `cleanup-plan-scope.json` retain nonsecret evidence.
Current **G0 FAIL**, **G1-G5 NOT TESTED**; actual cleanup is independent of G5.

Executed command:
`.\scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3 -Destroy`.
The script validated the exact subscription/group/tag/default workspace,
created and inspected a saved destroy plan, then **applied that exact plan
noninteractively** (not merely a rehearsal).

Residuals: Foundry account `ai-pa-memory-a7d6efcb` has a soft-deleted record
with reported scheduled purge **2026-12-14T21:57:08.350062Z**.
Workspace `log-pa-memory-a7d6efcb` has a soft-deleted record; the documented
recovery window is **14 days**. Neither was purged or recovered.
The model deployment was deleted **before** the Foundry account (successful
delete event **21:56:21 UTC**, account delete **21:57:09 UTC**); it was Standard,
not a provisioned-throughput deployment. Incurred consumption remains payable,
and final billing/retained service data should be checked in Cost Management;
deletion is not a refund or a blanket zero-cost guarantee.
At the earlier illustrative Cosmos rate, roughly 1.5 hours of 400 RU/s
corresponds to about **$0.05**, plus any metered storage/logs/compute/tax;
this is an estimate, **not an actual invoice**.
See [Foundry deletion](https://learn.microsoft.com/en-us/azure/ai-services/recover-purge-resources)
and [workspace retention](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/delete-workspace).

The sections below preserve the deployment history and reusable source
contract. Do **not** recreate resources or publish to removed endpoints without
new authorization and governance resolution.

All customer resources are in **westus3**, in **rg-pa-memory-demo-wus3**.
No import or reuse of the unrelated existing Foundry account is permitted.
AzureRM **5.16.0**, AzAPI **2.14.0**, Terraform **1.13.5** are pinned with a
committable lock file. The documented API pins are in `docs\DECISIONS.md`.
AzAPI is used for exact APIs and Storage/Cosmos to avoid AzureRM exporting keys.
Only the resource group and dynamic operator identity use AzureRM.
The blob service `default` is Azure-created with the **new** dedicated Storage
account; AzAPI updates its retention settings instead of attempting to recreate
or import it. Foundry project/model mutations share an account lock to avoid
Azure's concurrent-operation conflict.

**Live blocker (December 12):** Terraform apply succeeded, but inherited
management-group **MCAPSGovDeployPolicies** forces Storage and Cosmos
`publicNetworkAccess=Disabled` through **StorageAccount_PublicNetwork_Modify**
and **CosmosDB_PublicNetwork_Modify**. Public Functions cannot reach these
dependencies. No exemption, policy edit or forbidden networking was attempted.
At initial deployment those resources remained active/billable; the authorized
cleanup above has now removed them. Architect's superseding verdict is **current
G0 FAIL for this environment's public-architecture prerequisite; G1-G5 NOT
TESTED**, not a rejection of successful Terraform apply. Governance resolution is
required; the apply wrapper refuses to fight known disabled dependency policy.
`scripts\verify-infra.ps1` persists nonsecret exact readbacks to ignored
`infra\artifacts\verification.json` and fails on this real blocker.
The repeat plan intentionally exposes **two policy drifts** rather than hiding
them with `ignore_changes`; it is not a clean operational deployment.

## Deploy and verify

Run from the repository root with the authorized default Azure CLI subscription:

```powershell
.\scripts\deploy-infra.ps1          # fmt/init/validate, scope review, quota/capacity
.\scripts\deploy-infra.ps1 -Apply   # execute reviewed creation-only plan
$env:TF_VAR_subscription_id = az account show --query id -o tsv
terraform '-chdir=infra' plan -input=false -detailed-exitcode
terraform '-chdir=infra' output -json handoff
```

The deploy script protects `infra\` ACLs to the current Windows identity and
SYSTEM before writing local state. Use encrypted local disks; do not share
state, saved plans, provider debug logs or artifacts. State contains operator
object IDs but no generated/retrieved account/host/scope keys. It is **not**
an encrypted remote backend. Terraform state/plan/settings/package artifacts
are ignored by Git; `.terraform.lock.hcl` is intentionally tracked.
Do not enable Terraform HTTP/debug logging.

Cosmos uses **pa_memory**, containers **case_memories / memory_history /
procedures**, each partitioned on **/demoRunId** (case IDs are item attributes,
not authorization). Shared database **400 RU/s**, no autoscale, account total
throughput cap **400**. No TTL silently removes authoritative audit history.
Only the Function system-assigned identity has Cosmos data contributor, scoped
to `/dbs/pa_memory`. No agent identity has application Cosmos access.
Storage has no shared-key/public-blob access; Blob Data Owner on that dedicated
host account is the documented identity-based host-storage requirement and
includes deployment blobs. No Queue/Table roles are added for HTTP-only
custom handlers. Insights uses Entra ingestion and Metrics Publisher.
Operator Foundry User / Project Manager roles are confined to the new project.

## Cost boundary (USD estimate, not free and not a spending guarantee)

Assumptions: pay-as-you-go West US 3, no reservations, discounts or free grants,
730 hours/month, single write region, local backups, under 1 GB synthetic data,
under 1 GB host/package blobs, 100,000 one-second 2-GB Functions invocations,
one million uncached model input tokens and 250,000 output tokens per month.
Indicative public list rates; verify subscription pricing before extending use:

| Component | Boundary and estimate |
|---|---|
| Cosmos NoSQL | Fixed shared 400 RU/s, approximately $0.008 per 100 RU/s-hour: **$23.36/month**, **$1.54/48 hours**, plus about $0.25/GB-month storage. Throughput cap prevents unplanned RU provisioning; throttling is expected above 400 RU/s |
| Functions Linux Flex FC1 | 2 GB, maximum 2 instances, HTTP concurrency 1, zero always-ready. Approximately $0.000026/GB-s and $0.40/million executions: **$5.24/month** for assumed calls. Scaling limits concurrency, NOT total execution spend |
| gpt-4.1-mini Standard | Capacity 10 is a quota allocation, not provisioned-throughput hourly billing. Approx. $0.40/million input and $1.60/million output tokens: **$0.80/month** for assumed tokens. Model/API/agent calls are metered; capacity is not a hard dollar cap |
| Monitoring | Workspace PerGB2018, 30-day retention, daily cap 0.1 GB: approximately **$8.3/month** at 3 GB × $2.76/GB. Cap enforcement can overshoot and truncate traces; enable host sampling/redaction in package |
| Storage | Standard LRS Hot under 1 GB, small transaction volume: allow **$1/month**; transactions/egress extra |
| Foundry Basic | Microsoft-managed platform state is separate; agent/file/tool usage may incur additional metered charges, no claim of free Basic service |

Estimated **$39/month**, plus platform usage/egress/tax, or roughly **$3–$5**
for a small 48-hour rehearsal. These are planning assumptions, not an invoice
or price-lock. Review Azure Cost Management daily; stop calls and explicitly
destroy the group after rehearsal. Retained Cosmos incurs RU cost even idle.
No Search, private networking, Container Apps or extra model deployments.
Pricing references: [Cosmos](https://azure.microsoft.com/pricing/details/cosmos-db/),
[Functions](https://azure.microsoft.com/pricing/details/functions/),
[Azure OpenAI](https://azure.microsoft.com/pricing/details/cognitive-services/openai-service/),
[Monitor](https://azure.microsoft.com/pricing/details/monitor/),
[Storage](https://azure.microsoft.com/pricing/details/storage/blobs/).

## MCP / agent-demo owner package contract

Live **nonsecret** names, IDs, actual Azure-assigned Function hostname, project
endpoint, Cosmos endpoint, identity and storage are emitted as `handoff` and
saved to ignored **infra\artifacts\handoff.json** after apply.
`package_ready=false` means **infrastructure only**, not a responsive MCP service.
Infrastructure provisions no scope secrets, host keys or project connections.

Required package `host.json` settings:
`configurationProfile: "mcp-custom-handler"` and
`customHandler.http.defaultAuthorizationLevel: "function"`; Python handler,
stateless Streamable HTTP routes `/mcp/phase1`, `/mcp/phase2`, `/mcp/phase3`.
Do **not** use the sample's anonymous default. Both `x-functions-key` and an
independent route/phase/run/case-bound `x-memory-scope-key` are required.
Unknown/expired credentials fail closed before discovery or Cosmos access.
Infra sets preview flag, PYTHONPATH, COSMOS_ENDPOINT, COSMOS_DATABASE,
MEMORY_AUTH_REQUIRED=true, managed-identity host storage and AAD telemetry.
Do not use Cosmos keys/connection strings or grant agents Cosmos roles.

Exact package publish command from `app\mcp` after owner builds/tests package:

```powershell
$h = Get-Content ..\..\infra\artifacts\handoff.json -Raw | ConvertFrom-Json
$func = '..\..\.tools\functions-core-tools\node_modules\azure-functions-core-tools\bin\func.exe'
& $func azure functionapp publish $h.function.name --python
```

Core Tools performs a remote build by default; package root must contain
`host.json`, handler and `requirements.txt`; dependencies must arrive under
`.python_packages\lib\site-packages`. For a prebuilt package, owner may use
`--no-build` after verifying compatible Linux Python dependencies.
Flex uses OneDeploy, **not** legacy `az functionapp deployment source config-zip`
or `WEBSITE_RUN_FROM_PACKAGE`.

Secure owner retrieval **after package startup**, never print the value:

```powershell
$h = Get-Content .\infra\artifacts\handoff.json -Raw | ConvertFrom-Json
$hostKey = az functionapp keys list --resource-group $h.resource_group.name `
    --name $h.function.name --query 'functionKeys.default' -o tsv
if ($LASTEXITCODE -ne 0 -or -not $hostKey) { throw 'Host key unavailable; verify host storage/RBAC/startup.' }
# Keep $hostKey only in process memory; secure agent-demo scripts inject it,
# plus their independently scoped credential, into RemoteTool CustomKeys.
# Never echo, transcript, write to disk, Terraform, prompts or traces.
Remove-Variable hostKey
```

Agent-demo owns project connection API **2026-11-01**, CustomKeys dictionary
with the two exact headers, three distinct targets, and agent definitions.
Terraform must not subsequently manage connection credentials or host keys.
Re-run plans after owner deployment: app settings are initialized inline and
not exported; no code/package is managed by Terraform. Review any future
siteConfig changes before applying so they cannot overwrite owner auth config.

## Safe cleanup rehearsal and later destruction

```powershell
.\scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3
# Only after user explicitly authorizes ending the active demo:
.\scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3 -Destroy
```

Default is a **non-destructive rehearsal**: refresh live resources, create a
protected ignored destroy plan, assert every state-managed ID is inside the
explicit dedicated group, check subscription/tag/region, delete nothing.
Missing state is a blocker, never a reason to fall back to broad group deletion.
Actual destruction deletes app, model, project/account, containers/database,
Cosmos, Storage/packages, logs and owned roles/group; data is intentionally lost.
Foundry may retain a recoverable deleted account tombstone; do not reuse/import
the unrelated account. The active demo has now been explicitly destroyed;
preserve source/evidence and do not recreate it without renewed authorization.
