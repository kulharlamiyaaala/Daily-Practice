<#
.SYNOPSIS
    Creates mock Azure App Registrations with expiring secrets for testing the automation.

.DESCRIPTION
    Generates test App Registrations with client secrets expiring in:
    - 15 days (Reminder Day 15 trigger)
    - 7 days  (Reminder Day 7 trigger)
    - 3 days  (Reminder Day 3 trigger)
    - 1 day   (Reminder Day 1 critical trigger)
    - 30 days (Out of scope - should be ignored)
#>

[CmdletBinding()]
param (
    [switch]$Cleanup = $false,
    [string]$Prefix = "TEST-APPMON-MOCK"
)

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
Connect-MgGraph -Scopes "Application.ReadWrite.All" -NoWelcome

if ($Cleanup) {
    Write-Host "Cleaning up test applications with prefix '$Prefix'..." -ForegroundColor Yellow
    $apps = Get-MgApplication -Filter "startsWith(displayName, '$Prefix')"
    foreach ($app in $apps) {
        Write-Host "Removing App: $($app.DisplayName) (Id: $($app.Id))" -ForegroundColor Red
        Remove-MgApplication -ApplicationId $app.Id
    }
    Write-Host "Cleanup completed." -ForegroundColor Green
    return
}

$scenarios = @(
    @{ Name = "$Prefix-15DAYS"; Days = 15; Description = "Secret expiring in exactly 15 days" },
    @{ Name = "$Prefix-7DAYS";  Days = 7;  Description = "Secret expiring in exactly 7 days" },
    @{ Name = "$Prefix-3DAYS";  Days = 3;  Description = "Secret expiring in exactly 3 days" },
    @{ Name = "$Prefix-1DAY";   Days = 1;  Description = "Secret expiring in exactly 1 day" },
    @{ Name = "$Prefix-30DAYS"; Days = 30; Description = "Secret expiring in 30 days (Should be ignored)" }
)

Write-Host "Creating Mock Applications for testing..." -ForegroundColor Cyan

foreach ($scenario in $scenarios) {
    Write-Host "`nCreating application: $($scenario.Name)..." -ForegroundColor Yellow
    
    # 1. Create App Registration
    $app = New-MgApplication -DisplayName $scenario.Name
    Write-Host "Created App ID: $($app.AppId)" -ForegroundColor Green

    # 2. Add expiring password credential
    $startDate = (Get-Date).ToUniversalTime()
    $endDate = $startDate.AddDays($scenario.Days)

    $passwordCredential = @{
        displayName = "Secret-Expiring-In-$($scenario.Days)-Days"
        startDateTime = $startDate
        endDateTime = $endDate
    }

    $secret = Add-MgApplicationPassword -ApplicationId $app.Id -PasswordCredential $passwordCredential
    Write-Host "Added secret with KeyId: $($secret.KeyId) expiring on $($endDate.ToString('yyyy-MM-dd HH:mm:ss UTC'))" -ForegroundColor Green
}

Write-Host "`nAll test applications created successfully! Now run the Logic App to test verification." -ForegroundColor Cyan
Write-Host "To remove these test apps later, run: .\test-mock-expiries.ps1 -Cleanup" -ForegroundColor Yellow

