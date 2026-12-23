<#
.SYNOPSIS
    Extracts unused/orphaned Azure resources using the local `az login` session
    and outputs an approval manifest CSV.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\config\settings.json'),
    [string]$OutputDir  = (Join-Path $PSScriptRoot '..\output'),
    [string]$LogDir     = (Join-Path $PSScriptRoot '..\logs'),
    [switch]$SkipEmptyResourceGroups
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Common.ps1')

$timestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
$manifestPath = Join-Path $OutputDir "unused-resources-$timestamp.csv"
$auditLogPath = Join-Path $LogDir "audit-$timestamp.jsonl"

$settings = Get-AutomationSettings -ConfigPath $ConfigPath
$account  = Assert-AzureContext -Settings $settings
Write-Host "Using Azure subscription: $($account.name) ($($account.id)) as $($account.user.name)" -ForegroundColor Cyan

$lockScopes = Get-ResourceLockScopes
$candidates = New-Object 'System.Collections.Generic.List[object]'

function Add-Candidate {
    param(
        [string]$Id,
        [string]$Name,
        [string]$Type,
        [string]$ResourceGroup,
        [string]$Location,
        [string]$ReasonUnused,
        $TimeCreated,
        $Tags,
        [int]$MinAgeThreshold
    )

    if (Test-ResourceExcluded -ResourceGroup $ResourceGroup -Tags $Tags -Settings $settings) {
        return
    }

    $ageDays = Get-AgeDays -TimeCreated $TimeCreated
    if ($null -ne $ageDays -and $ageDays -lt $MinAgeThreshold) {
        return
    }

    $hasLock = Test-ResourceLocked -ResourceId $Id -LockScopes $lockScopes
    $tagsJson = if ($Tags) { ($Tags | ConvertTo-Json -Compress -Depth 4) } else { '{}' }

    $candidates.Add([PSCustomObject]@{
        ResourceId     = $Id
        ResourceName   = $Name
        ResourceType   = $Type
        ResourceGroup  = $ResourceGroup
        Location       = $Location
        SubscriptionId = $account.id
        ReasonUnused   = $ReasonUnused
        AgeDays        = if ($null -ne $ageDays) { $ageDays } else { '' }
        Tags           = $tagsJson
        HasLock        = $hasLock
        ApprovalStatus = 'PENDING'
        ApprovedBy     = ''
        ApprovalTicket = ''
    })
}

Write-Host 'Querying unattached managed disks...'
$disks = az disk list -o json | ConvertFrom-Json
foreach ($d in $disks) {
    if ($d.diskState -eq 'Unattached') {
        Add-Candidate -Id $d.id -Name $d.name -Type 'Microsoft.Compute/disks' `
            -ResourceGroup $d.resourceGroup -Location $d.location `
            -ReasonUnused 'UnattachedDisk' -TimeCreated $d.timeCreated -Tags $d.tags `
            -MinAgeThreshold $settings.minAgeDays
    }
}

Write-Host 'Querying stale snapshots...'
$snapshots = az snapshot list -o json | ConvertFrom-Json
foreach ($s in $snapshots) {
    Add-Candidate -Id $s.id -Name $s.name -Type 'Microsoft.Compute/snapshots' `
        -ResourceGroup $s.resourceGroup -Location $s.location `
        -ReasonUnused "StaleSnapshot(>=$($settings.snapshotRetentionDays)d)" -TimeCreated $s.timeCreated -Tags $s.tags `
        -MinAgeThreshold $settings.snapshotRetentionDays
}

Write-Host 'Querying orphaned public IP addresses...'
$pips = az network public-ip list -o json | ConvertFrom-Json
foreach ($p in $pips) {
    if (-not $p.ipConfiguration -and -not $p.natGateway) {
        Add-Candidate -Id $p.id -Name $p.name -Type 'Microsoft.Network/publicIPAddresses' `
            -ResourceGroup $p.resourceGroup -Location $p.location `
            -ReasonUnused 'OrphanedPublicIP' -TimeCreated $null -Tags $p.tags `
            -MinAgeThreshold $settings.minAgeDays
    }
}

Write-Host 'Querying orphaned network interfaces...'
$nics = az network nic list -o json | ConvertFrom-Json
foreach ($n in $nics) {
    if (-not $n.virtualMachine -and -not $n.privateEndpoint) {
        Add-Candidate -Id $n.id -Name $n.name -Type 'Microsoft.Network/networkInterfaces' `
            -ResourceGroup $n.resourceGroup -Location $n.location `
            -ReasonUnused 'OrphanedNIC' -TimeCreated $null -Tags $n.tags `
            -MinAgeThreshold $settings.minAgeDays
    }
}

Write-Host 'Querying empty network security groups...'
$nsgs = az network nsg list -o json | ConvertFrom-Json
foreach ($nsg in $nsgs) {
    $hasSubnets = ($nsg.subnets -and $nsg.subnets.Count -gt 0)
    $hasNics    = ($nsg.networkInterfaces -and $nsg.networkInterfaces.Count -gt 0)
    if (-not $hasSubnets -and -not $hasNics) {
        Add-Candidate -Id $nsg.id -Name $nsg.name -Type 'Microsoft.Network/networkSecurityGroups' `
            -ResourceGroup $nsg.resourceGroup -Location $nsg.location `
            -ReasonUnused 'EmptyNSG' -TimeCreated $null -Tags $nsg.tags `
            -MinAgeThreshold $settings.minAgeDays
    }
}

if (-not $SkipEmptyResourceGroups) {
    Write-Host 'Querying empty resource groups...'
    $rgs = az group list -o json | ConvertFrom-Json
    foreach ($rg in $rgs) {
        $countStr = az resource list --resource-group $rg.name --query 'length(@)' -o tsv
        if ($LASTEXITCODE -eq 0 -and [int]$countStr -eq 0) {
            Add-Candidate -Id $rg.id -Name $rg.name -Type 'Microsoft.Resources/resourceGroups' `
                -ResourceGroup $rg.name -Location $rg.location `
                -ReasonUnused 'EmptyResourceGroup' -TimeCreated $null -Tags $rg.tags `
                -MinAgeThreshold $settings.minAgeDays
        }
    }
}

if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$candidates | Export-Csv -LiteralPath $manifestPath -NoTypeInformation -Encoding UTF8

Write-AuditLog -LogFilePath $auditLogPath -Entry @{
    operator       = $account.user.name
    subscriptionId = $account.id
    action         = 'EXTRACT_UNUSED'
    mode           = 'READ_ONLY'
    candidateCount = $candidates.Count
    manifestPath   = $manifestPath
    status         = 'SUCCESS'
}

Write-Host "Extraction complete. Found $($candidates.Count) candidate(s)." -ForegroundColor Green
Write-Host "Manifest:  $manifestPath"
Write-Host "Audit log: $auditLogPath"
