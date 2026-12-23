<#
.SYNOPSIS
  Helper script for local development and dry-run testing.
#>

param(
  [ValidateSet("infra", "app", "all")]
  [string]$Target = "app"
)

Write-Host "🚀 Dhondu CloudMart Local Runner: Target = $Target" -ForegroundColor Cyan

if ($Target -eq "app" -or $Target -eq "all") {
  Write-Host "`n📦 Starting Node.js Microservice locally..." -ForegroundColor Green
  Set-Location -Path "$PSScriptRoot\..\src"
  if (-not (Test-Path "node_modules")) {
    npm install
  }
  Write-Host "Opening local app on http://localhost:8080..." -ForegroundColor Yellow
  npm start
}

if ($Target -eq "infra" -or $Target -eq "all") {
  Write-Host "`n🏗️ Initializing Terraform Infrastructure..." -ForegroundColor Green
  Set-Location -Path "$PSScriptRoot\..\infra"
  terraform init
  terraform plan
}

