<#
.SYNOPSIS
    Automated pre-flight check and deployment script for Azure Credential Expiry Monitoring.

.DESCRIPTION
    Checks Azure CLI authentication, validates terraform presence, checks terraform.tfvars,
    executes terraform init and apply, and provides the deployed outputs.
#>

[CmdletBinding()]
param (
    [switch]$AutoApprove = $false
)

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Enterprise Credential Expiry Monitoring - Deployment Script " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check Terraform
Write-Host "[1/5] Checking Terraform CLI..." -ForegroundColor Yellow
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Error "Terraform CLI is not installed or not in system PATH. Please install Terraform."
    exit 1
}
Write-Host "Terraform CLI detected: $(terraform version -json | ConvertFrom-Json | Select-Object -ExpandProperty terraform_version)" -ForegroundColor Green

# 2. Check Azure CLI
Write-Host "[2/5] Checking Azure CLI authentication..." -ForegroundColor Yellow
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI ('az') is not installed. Please install Azure CLI."
    exit 1
}

$azAccount = az account show 2>$null | ConvertFrom-Json
if (-not $azAccount) {
    Write-Error "Not logged into Azure CLI. Please run 'az login' before running this script."
    exit 1
}
Write-Host "Logged in as: $($azAccount.user.name) (Subscription: $($azAccount.name))" -ForegroundColor Green

# 3. Check terraform.tfvars
$tfDir = Join-Path $PSScriptRoot "..\terraform"
$tfVarsPath = Join-Path $tfDir "terraform.tfvars"

Write-Host "[3/5] Verifying terraform.tfvars configuration..." -ForegroundColor Yellow
if (-not (Test-Path $tfVarsPath)) {
    $examplePath = Join-Path $tfDir "terraform.tfvars.example"
    Write-Warning "terraform.tfvars not found in $tfDir!"
    Write-Host "Creating terraform.tfvars from template. Please review and update values if needed." -ForegroundColor Cyan
    Copy-Item $examplePath $tfVarsPath
}
Write-Host "Configuration file verified: $tfVarsPath" -ForegroundColor Green

# 4. Terraform Init
Write-Host "[4/5] Initializing Terraform in $tfDir..." -ForegroundColor Yellow
Push-Location $tfDir
try {
    terraform init
    
    # 5. Terraform Apply
    Write-Host "[5/5] Running Terraform Apply..." -ForegroundColor Yellow
    if ($AutoApprove) {
        terraform apply -auto-approve
    } else {
        terraform apply
    }

    Write-Host "`nDeployment completed successfully!" -ForegroundColor Green
    Write-Host "Outputs:" -ForegroundColor Cyan
    terraform output
}
finally {
    Pop-Location
}

