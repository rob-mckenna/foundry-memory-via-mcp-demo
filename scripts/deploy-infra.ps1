[CmdletBinding()]
param([switch]$Apply)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$infra = Join-Path $root 'infra'
$expectedGroup = 'rg-pa-memory-demo-wus3'

function Invoke-Terraform {
    param([string[]]$Arguments)
    & terraform "-chdir=$infra" @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Terraform failed: $($Arguments[0])" }
}

$account = az account show -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or $account.state -ne 'Enabled') { throw 'An enabled Azure CLI subscription is required.' }
$env:TF_VAR_subscription_id = $account.id
$env:TF_IN_AUTOMATION = 'true'
Remove-Item Env:TF_LOG, Env:TF_LOG_PATH -ErrorAction SilentlyContinue
$me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
& icacls $infra /inheritance:r /grant:r "${me}:(OI)(CI)F" 'SYSTEM:(OI)(CI)F' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Failed to protect local state directory.' }
Invoke-Terraform -Arguments @('fmt', '-check')
Invoke-Terraform -Arguments @('init', '-input=false', '-no-color')
Invoke-Terraform -Arguments @('validate', '-no-color')
$workspace = & terraform "-chdir=$infra" workspace show
if ($workspace -ne 'default') { throw 'Only the dedicated default workspace is supported.' }
if (-not (Test-Path (Join-Path $infra 'terraform.tfstate'))) {
    $exists = az group exists --name $expectedGroup -o tsv
    if ($LASTEXITCODE -ne 0 -or $exists -ne 'false') { throw 'Dedicated group already exists or could not be checked; do not import/reuse it.' }
} elseif ($Apply) {
    $existing = & terraform "-chdir=$infra" output -json handoff | ConvertFrom-Json
    if ($LASTEXITCODE -eq 0 -and $existing) {
        foreach ($id in @($existing.storage.id, $existing.cosmos.id)) {
            $access = az resource show --ids $id --query properties.publicNetworkAccess -o tsv
            if ($LASTEXITCODE -ne 0) { throw 'Cannot verify current dependency network access.' }
            if ($access -eq 'Disabled') {
                throw 'Governance blocks public dependencies. Resolve through governance before another apply; never fight policy or hide drift.'
            }
        }
    }
}

$providers = @('Microsoft.CognitiveServices', 'Microsoft.Web', 'Microsoft.Storage', 'Microsoft.DocumentDB',
    'Microsoft.Authorization', 'Microsoft.Insights', 'Microsoft.OperationalInsights', 'Microsoft.App')
foreach ($provider in $providers) {
    $registered = az provider show -n $provider --query registrationState -o tsv
    if ($LASTEXITCODE -ne 0 -or $registered -ne 'Registered') { throw "Required provider not Registered: $provider" }
}

Invoke-Terraform -Arguments @('plan', '-input=false', '-no-color', '-out=deploy.tfplan')
$plan = & terraform "-chdir=$infra" show -json (Join-Path $infra 'deploy.tfplan') | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect saved plan.' }
$types = @('Microsoft.CognitiveServices/accounts', 'Microsoft.CognitiveServices/accounts/projects',
    'Microsoft.CognitiveServices/accounts/deployments', 'Microsoft.Storage/storageAccounts',
    'Microsoft.Storage/storageAccounts/blobServices', 'Microsoft.Storage/storageAccounts/blobServices/containers',
    'Microsoft.DocumentDB/databaseAccounts', 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases',
    'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers', 'Microsoft.DocumentDB/databaseAccounts/sqlRoleAssignments',
    'Microsoft.OperationalInsights/workspaces', 'Microsoft.Insights/components',
    'Microsoft.Web/serverfarms', 'Microsoft.Web/sites', 'Microsoft.Authorization/roleAssignments')
foreach ($change in $plan.resource_changes) {
    if ($change.mode -eq 'data') { continue }
    if ($change.change.actions -contains 'delete') { throw "Destructive action blocked: $($change.address)" }
    $after = $change.change.after
    if ($change.type -eq 'azurerm_resource_group') {
        if ($after.name -ne $expectedGroup) { throw 'Unexpected resource group.' }
    } elseif ($change.type -in @('azapi_resource', 'azapi_update_resource')) {
        if (($after.type -split '@')[0] -notin $types) { throw "Unexpected type: $($after.type)" }
        if ($after.parent_id -and $after.parent_id -notlike "/subscriptions/$($account.id)/resourceGroups/$expectedGroup*") {
            throw "Out-of-scope parent: $($change.address)"
        }
        if ($after.resource_id -and $after.resource_id -notlike "/subscriptions/$($account.id)/resourceGroups/$expectedGroup/*") {
            throw "Out-of-scope update: $($change.address)"
        }
    } else { throw "Unexpected provider resource: $($change.type)" }
    if ($after.location -and $after.location -ne 'westus3') { throw "Region mismatch: $($change.address)" }
}
Write-Output 'Plan reviewed: dedicated group only, allowlisted resources, westus3, no deletions.'

# Refresh exact regional quota/capacity immediately before any allocation.
$cliPython = Join-Path (Split-Path (Get-Command az).Source) '..\python.exe'
$usageUrl = "https://management.azure.com/subscriptions/$($account.id)/providers/Microsoft.CognitiveServices/locations/westus3/usages?api-version=2023-05-01"
$usage = & $cliPython -IBm azure.cli rest --method get --url $usageUrl -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Quota read failed.' }
$quota = $usage.value | Where-Object { $_.name.value -eq 'OpenAI.Standard.gpt4.1-mini' }
if (-not $quota -or ($quota.limit - $quota.currentValue) -lt 10) { throw 'Insufficient exact regional Standard quota; no fallback allowed.' }
$capacityUrl = "https://management.azure.com/subscriptions/$($account.id)/providers/Microsoft.CognitiveServices/locations/westus3/modelCapacities?api-version=2026-11-01&modelFormat=OpenAI&modelName=gpt-4.1-mini&modelVersion=2025-04-14"
$capacities = & $cliPython -IBm azure.cli rest --method get --url $capacityUrl -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Regional model capacity read failed.' }
$capacity = $capacities.value | Where-Object {
    $_.properties.skuName -eq 'Standard' -and $_.properties.availableCapacity -ge 10
}
if (-not $capacity) { throw 'Exact model Standard capacity unavailable; no region/SKU fallback allowed.' }
Write-Output ("Quota: used {0}, limit {1}, unit {2}; exact Standard available capacity {3}; checked {4}" -f
    $quota.currentValue, $quota.limit, $quota.unit, $capacity[0].properties.availableCapacity, (Get-Date -Format o))
if ($Apply) {
    Invoke-Terraform -Arguments @('apply', '-input=false', '-no-color', 'deploy.tfplan')
    $artifacts = Join-Path $infra 'artifacts'
    New-Item -ItemType Directory -Force $artifacts | Out-Null
    $handoff = & terraform "-chdir=$infra" output -json handoff
    if ($LASTEXITCODE -ne 0) { throw 'Failed to obtain nonsecret handoff.' }
    $handoff | Set-Content (Join-Path $artifacts 'handoff.json') -Encoding utf8
    & (Join-Path $PSScriptRoot 'verify-infra.ps1')
}
