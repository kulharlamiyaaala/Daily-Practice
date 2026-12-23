<#
.SYNOPSIS
  Automates creation of Microsoft Entra ID (Azure AD) Service Principal for GitHub Actions CI/CD.

.DESCRIPTION
  This script creates an RBAC Contributor role assignment for GitHub Actions,
  and outputs the exact JSON to paste into GitHub Secrets as AZURE_CREDENTIALS.
#>

param(
  [Parameter(Mandatory=$false)]
  [string]$SubscriptionId = "",
  
  [Parameter(Mandatory=$false)]
  [string]$AppName = "sp-dhondu-landingzone-github"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Azure Landing Zone: GitHub Actions Credentials Setup   " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check Azure CLI Login
$account = az account show --output json 2>$null | ConvertFrom-Json
if (-not $account) {
  Write-Host "❌ Not logged in to Azure CLI. Running 'az login'..." -ForegroundColor Yellow
  az login
  $account = az account show --output json | ConvertFrom-Json
}

if (-not $SubscriptionId) {
  $SubscriptionId = $account.id
}

Write-Host "Using Subscription ID: $SubscriptionId" -ForegroundColor Green

# 2. Create Service Principal with Contributor Role
Write-Host "Creating Service Principal: $AppName..." -ForegroundColor Yellow

$spJson = az ad sp create-for-rbac `
  --name $AppName `
  --role contributor `
  --scopes "/subscriptions/$SubscriptionId" `
  --sdk-auth `
  --output json

Write-Host "`n✅ SUCCESS! Copy the entire JSON block below into your GitHub Secrets:" -ForegroundColor Green
Write-Host "Secret Name: AZURE_CREDENTIALS" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------" -ForegroundColor DarkGray
Write-Host $spJson -ForegroundColor White
Write-Host "----------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "👉 Go to: GitHub Repo -> Settings -> Secrets and variables -> Actions -> New repository secret`n"

