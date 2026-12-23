<#
.SYNOPSIS
    Assigns Microsoft Graph 'Application.Read.All' Application permission to the Managed Identity.

.DESCRIPTION
    Entra ID portal prevents direct Graph API app-role assignment to Managed Identities in the UI.
    This script automates the assignment using Microsoft Graph PowerShell SDK.

.EXAMPLE
    .\grant-graph-permissions.ps1 -ManagedIdentityName "id-appmon-prod-scanner"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ManagedIdentityName = "id-appmon-prod-scanner",

    [Parameter(Mandatory = $false)]
    [string]$PermissionName = "Application.Read.All"
)

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host " Assigning Microsoft Graph Permissions to Managed Identity" -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan

# 1. Check if Microsoft.Graph PowerShell module is available
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Applications)) {
    Write-Warning "Microsoft.Graph.Applications module not found. Installing..."
    Install-Module Microsoft.Graph.Applications -Scope CurrentUser -Repository PSGallery -Force
}

# 2. Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph with required administrative scopes..." -ForegroundColor Yellow
Connect-MgGraph -Scopes "AppRoleAssignment.ReadWrite.All", "Application.Read.All" -NoWelcome

# 3. Locate Managed Identity Service Principal
Write-Host "Searching for Service Principal for '$ManagedIdentityName'..." -ForegroundColor Yellow
$MI_SP = Get-MgServicePrincipal -Filter "displayName eq '$ManagedIdentityName'"
if (-not $MI_SP) {
    Write-Error "Managed Identity Service Principal '$ManagedIdentityName' not found! Ensure Terraform has run first."
    exit 1
}
Write-Host "Found Managed Identity Principal ID: $($MI_SP.Id)" -ForegroundColor Green

# 4. Locate Microsoft Graph Enterprise Application
$GraphAppId = "00000003-0000-0000-c000-000000000000"
$Graph_SP = Get-MgServicePrincipal -Filter "appId eq '$GraphAppId'"

# 5. Locate target App Role
$AppRole = $Graph_SP.AppRoles | Where-Object { $_.Value -eq $PermissionName -and $_.AllowedMemberTypes -contains "Application" }
if (-not $AppRole) {
    Write-Error "Permission '$PermissionName' not found in Microsoft Graph AppRoles!"
    exit 1
}

# 6. Check if already assigned
$ExistingAssignment = Get-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $MI_SP.Id | Where-Object { $_.AppRoleId -eq $AppRole.Id }
if ($ExistingAssignment) {
    Write-Host "Permission '$PermissionName' is already assigned to '$ManagedIdentityName'!" -ForegroundColor Green
} else {
    Write-Host "Assigning '$PermissionName' to '$ManagedIdentityName'..." -ForegroundColor Yellow
    New-MgServicePrincipalAppRoleAssignment `
        -ServicePrincipalId $MI_SP.Id `
        -PrincipalId $MI_SP.Id `
        -ResourceId $Graph_SP.Id `
        -AppRoleId $AppRole.Id | Out-Null
    Write-Host "Successfully assigned '$PermissionName' to Managed Identity!" -ForegroundColor Green
}

