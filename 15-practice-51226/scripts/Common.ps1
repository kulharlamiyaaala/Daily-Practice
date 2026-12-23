# Shared helpers for Azure unused resource extraction and approval-based deletion.

function Get-AutomationSettings {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath
    )

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        throw "Configuration file not found: $ConfigPath"
    }

    $settings = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
    if (-not $settings.allowedSubscriptionIds -or $settings.allowedSubscriptionIds.Count -eq 0) {
        throw "settings.json must define at least one subscription in 'allowedSubscriptionIds'."
    }
    return $settings
}

function Assert-AzureContext {
    param(
        [Parameter(Mandatory = $true)]
        $Settings
    )

    $raw = az account show --output json 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Azure CLI context check failed. Run 'az login' first. Details: $raw"
    }

    $account = $raw | ConvertFrom-Json
    if ($Settings.allowedSubscriptionIds -notcontains $account.id) {
        throw "Active subscription '$($account.name)' ($($account.id)) is not in allowedSubscriptionIds."
    }

    return $account
}

function Get-ResourceLockScopes {
    $raw = az lock list --output json 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed to query resource locks: $raw"
        return @()
    }

    $locks = $raw | ConvertFrom-Json
    $scopes = @()
    foreach ($lock in $locks) {
        # Lock ID format: <scope>/providers/Microsoft.Authorization/locks/<lockName>
        $idx = $lock.id.IndexOf('/providers/Microsoft.Authorization/locks/', [System.StringComparison]::OrdinalIgnoreCase)
        if ($idx -gt 0) {
            $scopes += $lock.id.Substring(0, $idx)
        }
    }
    return $scopes
}

function Test-ResourceLocked {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ResourceId,
        [AllowEmptyCollection()]
        [string[]]$LockScopes
    )

    if (-not $LockScopes -or $LockScopes.Count -eq 0) {
        return $false
    }

    foreach ($scope in $LockScopes) {
        if ($ResourceId.Equals($scope, [System.StringComparison]::OrdinalIgnoreCase) -or
            $ResourceId.StartsWith("$scope/", [System.StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
    }
    return $false
}

function Test-ResourceExcluded {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ResourceGroup,
        $Tags,
        [Parameter(Mandatory = $true)]
        $Settings
    )

    if ($Settings.excludedResourceGroups) {
        foreach ($rg in $Settings.excludedResourceGroups) {
            if ($ResourceGroup.Equals($rg, [System.StringComparison]::OrdinalIgnoreCase)) {
                return $true
            }
        }
    }

    if ($Tags -and $Settings.excludedTags) {
        $tagProps = $Tags.PSObject.Properties
        foreach ($rule in $Settings.excludedTags.PSObject.Properties) {
            foreach ($tp in $tagProps) {
                if ($tp.Name.Equals($rule.Name, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $val = [string]$tp.Value
                    foreach ($blockedVal in $rule.Value) {
                        if ($val.Equals([string]$blockedVal, [System.StringComparison]::OrdinalIgnoreCase)) {
                            return $true
                        }
                    }
                }
            }
        }
    }

    return $false
}

function Get-AgeDays {
    param(
        $TimeCreated
    )

    if (-not $TimeCreated) {
        return $null
    }

    try {
        $created = [DateTimeOffset]::Parse([string]$TimeCreated)
        return [int][Math]::Floor(([DateTimeOffset]::UtcNow - $created).TotalDays)
    }
    catch {
        return $null
    }
}

function Write-AuditLog {
    param(
        [Parameter(Mandatory = $true)]
        [string]$LogFilePath,
        [Parameter(Mandatory = $true)]
        [hashtable]$Entry
    )

    $dir = Split-Path -Parent $LogFilePath
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $Entry['timestampUtc'] = [DateTimeOffset]::UtcNow.ToString('o')
    $jsonLine = ($Entry | ConvertTo-Json -Compress -Depth 6)
    Add-Content -LiteralPath $LogFilePath -Value $jsonLine -Encoding UTF8
}
