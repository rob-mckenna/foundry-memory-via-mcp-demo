[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$infra = Join-Path (Split-Path $PSScriptRoot -Parent) 'infra'
$h = & terraform "-chdir=$infra" output -json handoff | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Terraform nonsecret handoff unavailable.' }
$subscription = az account show --query id -o tsv
if ($LASTEXITCODE -ne 0 -or $h.resource_group.id -ne "/subscriptions/$subscription/resourceGroups/rg-pa-memory-demo-wus3") {
    throw 'Active subscription does not match the dedicated state.'
}
$cliPython = Join-Path (Split-Path (Get-Command az).Source) '..\python.exe'
function Read-Resource([string]$Id, [string]$Api) {
    $result = & $cliPython -IBm azure.cli rest --method get --url "https://management.azure.com${Id}?api-version=$Api" -o json
    if ($LASTEXITCODE -ne 0) { throw "Resource read failed: $Id" }
    return ($result | ConvertFrom-Json)
}
function Assert-Contract([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
$foundry = Read-Resource $h.foundry.id '2026-11-01'
$project = Read-Resource $h.foundry.project_id '2026-11-01'
$model = Read-Resource "$($h.foundry.id)/deployments/pa-memory-model" '2026-11-01'
$function = Read-Resource $h.function.id '2025-03-01'
$storage = Read-Resource $h.storage.id '2026-09-01'
$cosmos = Read-Resource $h.cosmos.id '2026-03-15'
$workspace = Read-Resource $h.monitoring.workspace_id '2026-03-01'
foreach ($resource in @($foundry, $project, $function, $storage, $cosmos, $workspace)) {
    Assert-Contract (($resource.location -replace ' ', '').ToLowerInvariant() -eq 'westus3') 'Customer resource outside West US 3.'
}
Assert-Contract ($foundry.kind -eq 'AIServices' -and $foundry.sku.name -eq 'S0' -and
    $foundry.properties.allowProjectManagement -eq $true) 'Foundry account contract mismatch.'
Assert-Contract ($model.properties.provisioningState -eq 'Succeeded' -and $model.sku.name -eq 'Standard' -and
    $model.sku.capacity -eq 10 -and $model.properties.model.name -eq 'gpt-4.1-mini' -and
    $model.properties.model.version -eq '2025-04-14') 'Model allocation contract mismatch.'
Assert-Contract ($function.properties.httpsOnly -eq $true -and
    $function.properties.functionAppConfig.runtime.name -eq 'python' -and
    $function.properties.functionAppConfig.runtime.version -eq '3.12' -and
    $function.properties.functionAppConfig.deployment.storage.authentication.type -eq 'SystemAssignedIdentity') 'Function runtime/storage/HTTPS mismatch.'
Assert-Contract ($cosmos.properties.disableLocalAuth -eq $true -and $cosmos.properties.locations.Count -eq 1 -and
    $cosmos.properties.capacity.totalThroughputLimit -eq 400) 'Cosmos auth/region/cost contract mismatch.'
Assert-Contract ($storage.properties.allowSharedKeyAccess -eq $false -and $storage.properties.allowBlobPublicAccess -eq $false) 'Storage local/public blob auth mismatch.'
foreach ($container in $h.cosmos.containers) {
    $r = Read-Resource "$($h.cosmos.database_id)/containers/$container" '2026-03-15'
    Assert-Contract ($r.properties.resource.partitionKey.paths[0] -eq '/demoRunId') 'Cosmos partition key mismatch.'
}
$roles = az cosmosdb sql role assignment list --account-name $h.cosmos.name --resource-group $h.resource_group.name -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Cosmos role read failed.' }
$applicationRole = @($roles | Where-Object {
    $_.principalId -eq $h.function.principal_id -and $_.scope -eq $h.cosmos.data_scope -and
    $_.roleDefinitionId -eq "$($h.cosmos.id)/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
})
Assert-Contract ($applicationRole.Count -eq 1) 'Function Cosmos DB-scoped data RBAC missing.'
$armRoles = az role assignment list --assignee-object-id $h.function.principal_id --all -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Function management role read failed.' }
Assert-Contract (@($armRoles | Where-Object { $_.roleDefinitionName -eq 'Storage Blob Data Owner' -and $_.scope -eq $h.storage.id }).Count -eq 1) 'Host storage data role missing.'
Assert-Contract (@($armRoles | Where-Object { $_.roleDefinitionName -eq 'Monitoring Metrics Publisher' -and $_.scope -eq $h.monitoring.insights_id }).Count -eq 1) 'Telemetry ingestion role missing.'
$evidence = [ordered]@{
    timestamp = Get-Date -Format o
    resource_group = $h.resource_group.name
    resource_contract = 'PASS'
    model_allocation = 'PASS'
    identity_roles = 'PASS'
    function_public_access = $function.properties.publicNetworkAccess
    storage_public_access = $storage.properties.publicNetworkAccess
    cosmos_public_access = $cosmos.properties.publicNetworkAccess
    package_deployed = $false
    integration_gate = 'NOT TESTED'
}
$directory = Join-Path $infra 'artifacts'
New-Item -ItemType Directory -Force $directory | Out-Null
$evidence | ConvertTo-Json | Set-Content (Join-Path $directory 'verification.json') -Encoding utf8
$evidence | ConvertTo-Json
Assert-Contract ($storage.properties.publicNetworkAccess -eq 'Enabled' -and $cosmos.properties.publicNetworkAccess -eq 'Enabled') 'BLOCKED: Storage/Cosmos public access disabled by inherited governance. No policy bypass or forbidden networking is authorized. Resources remain billable; G1 NOT TESTED.'
