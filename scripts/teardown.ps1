[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('rg-pa-memory-demo-wus3')][string]$ResourceGroup,
    [switch]$Destroy
)

$ErrorActionPreference = 'Stop'
$infra = Join-Path (Split-Path $PSScriptRoot -Parent) 'infra'
if (-not (Test-Path (Join-Path $infra 'terraform.tfstate'))) { throw 'Local state missing; never fall back to group deletion.' }
$subscription = az account show --query id -o tsv
if ($LASTEXITCODE -ne 0) { throw 'Azure CLI authentication required.' }
$env:TF_VAR_subscription_id = $subscription
Remove-Item Env:TF_LOG, Env:TF_LOG_PATH -ErrorAction SilentlyContinue
$workspace = & terraform "-chdir=$infra" workspace show
if ($LASTEXITCODE -ne 0 -or $workspace -ne 'default') { throw 'Only the dedicated default workspace is supported.' }
$handoff = & terraform "-chdir=$infra" output -json handoff | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or $handoff.resource_group.name -ne $ResourceGroup -or
    $handoff.resource_group.id -ne "/subscriptions/$subscription/resourceGroups/$ResourceGroup") {
    throw 'State/subscription/dedicated-group mismatch.'
}
$group = az group show --name $ResourceGroup -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or $group.tags.workload -ne 'pa-memory-demo' -or $group.location -ne 'westus3') {
    throw 'Live dedicated workload tag/region mismatch.'
}
& terraform "-chdir=$infra" plan -destroy -input=false -no-color '-out=teardown.tfplan'
if ($LASTEXITCODE -ne 0) { throw 'Destroy rehearsal plan failed.' }
$plan = & terraform "-chdir=$infra" show -json (Join-Path $infra 'teardown.tfplan') | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect destroy plan.' }
$scope = "/subscriptions/$subscription/resourceGroups/$ResourceGroup"
foreach ($change in $plan.resource_changes) {
    if ($change.mode -eq 'data') { continue }
    $id = $change.change.before.id
    if (-not $id -or ($id -ne $scope -and -not $id.StartsWith("$scope/", [StringComparison]::OrdinalIgnoreCase))) {
        throw "Out-of-scope destruction blocked: $($change.address)"
    }
    if ($change.change.actions -contains 'create') { throw 'Unexpected creation in teardown plan.' }
}
Write-Output 'Rehearsal passed: Terraform destruction is scoped only to the explicitly named dedicated demo group. No resources deleted.'
if ($Destroy) {
    & terraform "-chdir=$infra" apply -input=false -no-color 'teardown.tfplan'
    if ($LASTEXITCODE -ne 0) { throw 'Terraform destruction failed; preserve state and diagnose.' }
    $exists = az group exists --name $ResourceGroup -o tsv
    if ($LASTEXITCODE -ne 0 -or $exists -ne 'false') { throw 'Group still exists; inspect remaining resources.' }
    $remaining = @(& terraform "-chdir=$infra" state list)
    if ($LASTEXITCODE -ne 0 -or @($remaining | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count -ne 0) {
        throw 'Terraform state is not empty; preserve state and inspect residuals.'
    }
    $artifacts = Join-Path $infra 'artifacts'
    New-Item -ItemType Directory -Force $artifacts | Out-Null
    [ordered]@{
        timestamp = Get-Date -Format o
        resource_group = $ResourceGroup
        cleanup = 'PASS'
        group_exists = $false
        state_resource_count = 0
        destruction = 'terraform apply of scope-inspected saved destroy plan'
        g0 = 'FAIL'
        g1_to_g5 = 'NOT TESTED'
        source_state_handoff_preserved = $true
        soft_deleted_service_records = 'Not purged; inspect retained service tombstones separately.'
    } | ConvertTo-Json | Set-Content (Join-Path $artifacts 'cleanup.json') -Encoding utf8
    Write-Output 'PASS: dedicated group absent and Terraform state empty. Source, state, plans and handoff preserved.'
}
