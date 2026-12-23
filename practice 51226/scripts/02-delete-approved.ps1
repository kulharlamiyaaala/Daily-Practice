<#
.SYNOPSIS
    Validates and deletes Azure resources explicitly marked APPROVED in the
    manifest CSV, using the local `az login` session. Defaults to Dry-Run mode.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ManifestPath,
    [switch]$Execute,
    [switch]$Force,
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\config\settings.json'),
    [string]$OutputDir  = (Join-Path $PSScriptRoot '..\output'),
    [string]$LogDir     = (Join-Path $PSScriptRoot '..\logs')
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Common.ps1')

if (-not (Test-Path -LiteralPath $ManifestPath)) {
    throw "Manifest CSV not found: $ManifestPath"
}

$timestamp   = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
$resultsPath = Join-Path $OutputDir "deletion-results-$timestamp.csv"
$auditLogPath = Join-Path $LogDir "audit-$timestamp.jsonl"
$mode        = if ($Execute) { 'LIVE_EXECUTE' } else { 'DRY_RUN' }

$settings = Get-AutomationSettings -ConfigPath $ConfigPath
$account  = Assert-AzureContext -Settings $settings
Write-Host "Mode: $mode | Subscription: $($account.name) ($($account.id)) | Operator: $($account.user.name)" -ForegroundColor Cyan

$rows = Import-Csv -LiteralPath $ManifestPath
$approved = @($rows | Where-Object { $_.ApprovalStatus -eq 'APPROVED' })

if ($approved.Count -eq 0) {
    Write-Host 'No rows with ApprovalStatus = APPROVED found. Nothing to do.' -ForegroundColor Yellow
    exit 0
}

if ($approved.Count -gt $settings.maxDeleteBatchSize) {
    throw "Approved count ($($approved.Count)) exceeds maxDeleteBatchSize ($($settings.maxDeleteBatchSize)). Split the batch."
}

foreach ($item in $approved) {
    if ([string]::IsNullOrWhiteSpace($item.ApprovedBy) -or [string]::IsNullOrWhiteSpace($item.ApprovalTicket)) {
        throw "Row '$($item.ResourceId)' is APPROVED but missing ApprovedBy or ApprovalTicket."
    }
    if ($item.SubscriptionId -and $item.SubscriptionId -ne $account.id) {
        throw "Row '$($item.ResourceId)' belongs to subscription '$($item.SubscriptionId)', not active '$($account.id)'."
    }
}

if ($Execute -and -not $Force) {
    $confirm = Read-Host "About to permanently delete $($approved.Count) resource(s) in '$($account.name)'. Type 'DELETE' to continue"
    if ($confirm -ne 'DELETE') {
        Write-Host 'Aborted by operator.' -ForegroundColor Yellow
        exit 1
    }
}

$lockScopes = Get-ResourceLockScopes
$results = New-Object 'System.Collections.Generic.List[object]'

function Test-StillUnused {
    param(
        [string]$ResourceType,
        $LiveResource
    )

    switch ($ResourceType) {
        'Microsoft.Compute/disks' {
            return ($LiveResource.properties.diskState -eq 'Unattached')
        }
        'Microsoft.Network/publicIPAddresses' {
            return (-not $LiveResource.properties.ipConfiguration -and -not $LiveResource.properties.natGateway)
        }
        'Microsoft.Network/networkInterfaces' {
            return (-not $LiveResource.properties.virtualMachine -and -not $LiveResource.properties.privateEndpoint)
        }
        'Microsoft.Network/networkSecurityGroups' {
            $hasSubnets = ($LiveResource.properties.subnets -and $LiveResource.properties.subnets.Count -gt 0)
            $hasNics    = ($LiveResource.properties.networkInterfaces -and $LiveResource.properties.networkInterfaces.Count -gt 0)
            return (-not $hasSubnets -and -not $hasNics)
        }
        'Microsoft.Resources/resourceGroups' {
            $cnt = az resource list --resource-group $LiveResource.name --query 'length(@)' -o tsv
            return ($LASTEXITCODE -eq 0 -and [int]$cnt -eq 0)
        }
        default {
            return $true
        }
    }
}

foreach ($item in $approved) {
    $status  = ''
    $message = ''

    # 1. Lock re-check
    if (Test-ResourceLocked -ResourceId $item.ResourceId -LockScopes $lockScopes) {
        $status  = 'BLOCKED_BY_LOCK'
        $message = 'Resource or parent scope has an active Azure Resource Lock.'
    }
    else {
        # 2. Live ARM existence & state re-check
        $liveJson = if ($item.ResourceType -eq 'Microsoft.Resources/resourceGroups') {
            az group show --name $item.ResourceName -o json 2>&1
        } else {
            az resource show --ids $item.ResourceId -o json 2>&1
        }

        if ($LASTEXITCODE -ne 0) {
            if ("$liveJson" -match 'ResourceNotFound|ResourceGroupNotFound|NotFound') {
                $status  = 'ALREADY_DELETED'
                $message = 'Resource no longer exists in Azure.'
            } else {
                $status  = 'FAILED'
                $message = "Failed to query live resource: $liveJson"
            }
        }
        else {
            $liveObj = $liveJson | ConvertFrom-Json
            if (Test-ResourceExcluded -ResourceGroup $item.ResourceGroup -Tags $liveObj.tags -Settings $settings) {
                $status  = 'BLOCKED_BY_TAG'
                $message = 'Resource now matches excludedResourceGroups or excludedTags.'
            }
            elseif (-not (Test-StillUnused -ResourceType $item.ResourceType -LiveResource $liveObj)) {
                $status  = 'STATE_CHANGED'
                $message = 'Resource is no longer unused/unattached.'
            }
            elseif (-not $Execute) {
                $status  = 'SKIPPED_DRY_RUN'
                $message = 'Pre-flight checks passed; skipped due to dry-run mode.'
            }
            else {
                # 3. Live deletion with retry
                $deleted = $false
                $lastErr = ''
                for ($attempt = 1; $attempt -le $settings.retryCount; $attempt++) {
                    if ($item.ResourceType -eq 'Microsoft.Resources/resourceGroups') {
                        $delOut = az group delete --name $item.ResourceName --yes 2>&1
                    } else {
                        $delOut = az resource delete --ids $item.ResourceId 2>&1
                    }

                    if ($LASTEXITCODE -eq 0) {
                        $deleted = $true
                        break
                    }
                    $lastErr = "$delOut"
                    if ($attempt -lt $settings.retryCount) {
                        Start-Sleep -Seconds $settings.retryDelaySeconds
                    }
                }

                if ($deleted) {
                    $status  = 'DELETED'
                    $message = 'Successfully deleted.'
                } else {
                    $status  = 'FAILED'
                    $message = "Delete failed after $($settings.retryCount) attempt(s): $lastErr"
                }
            }
        }
    }

    Write-AuditLog -LogFilePath $auditLogPath -Entry @{
        operator       = $account.user.name
        subscriptionId = $account.id
        action         = 'DELETE_RESOURCE'
        mode           = $mode
        resourceId     = $item.ResourceId
        approvalTicket = $item.ApprovalTicket
        approvedBy     = $item.ApprovedBy
        status         = $status
        message        = $message
    }

    $results.Add([PSCustomObject]@{
        ResourceId     = $item.ResourceId
        ResourceType   = $item.ResourceType
        ApprovalTicket = $item.ApprovalTicket
        ApprovedBy     = $item.ApprovedBy
        ExecutionStatus = $status
        Message        = $message
    })

    Write-Host "[$status] $($item.ResourceId) - $message"
}

if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$results | Export-Csv -LiteralPath $resultsPath -NoTypeInformation -Encoding UTF8
Write-Host "Results written to: $resultsPath" -ForegroundColor Green
Write-Host "Audit log written to: $auditLogPath" -ForegroundColor Green
