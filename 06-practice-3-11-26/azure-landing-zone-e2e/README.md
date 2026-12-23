# Azure Enterprise Landing Zone (End-to-End)

An enterprise-ready, production-grade **Azure Landing Zone** with end-to-end automation:
- **Configuration & Governance:** Resource Groups, Microsoft Entra ID (OIDC / Managed Identity), Defender for Cloud, Budget Alerts, and Log Analytics.
- **Infrastructure as Code (IaC):** Modular Terraform automating Virtual Network (VNet), Subnets, NSGs, Azure App Service, Virtual Machine, Function App, Azure SQL, Cosmos DB, and Storage Accounts.
- **Application Code:** Microservice with containerized Node.js app, connecting to Cosmos DB (Catalog), SQL (Orders), and Storage (Blobs).
- **Automated CI/CD Pipelines:** GitHub Actions for Infrastructure (`01-infra-landingzone.yml`) and App Deployment (`02-app-deploy.yml`).

---

## 🏗️ Architecture Topology

```
                          [ Internet Users ]
                                  │ (HTTPS)
                                  ▼
                    [ Microsoft Entra ID (OIDC / SSO) ]
                                  │
                                  ▼
   ╔════════════════════════════════════════════════════════════════════════╗
   ║  Virtual Network (vnet-landingzone-prod - 10.0.0.0/16)                 ║
   ║                                                                        ║
   ║  ┌──────────────────────────────────────────────────────────────────┐  ║
   ║  │ Public Subnet (10.0.1.0/24) - Ingress                            │  ║
   ║  │ └── Azure Load Balancer / Application Gateway                    │  ║
   ║  └───────────────────────────────┬──────────────────────────────────┘  ║
   ║                                  │ (Reverse Proxy)                     ║
   ║  ┌───────────────────────────────▼──────────────────────────────────┐  ║
   ║  │ App / Compute Subnet (10.0.2.0/24) - Private                     │  ║
   ║  │ ├── Azure App Service (Containerized Web App)                    │  ║
   ║  │ ├── Azure Function App (Serverless Webhook/Worker)               │  ║
   ║  │ └── Azure Virtual Machine (Batch Processing & Private CI Runner) │  ║
   ║  └───────────────────────────────┬──────────────────────────────────┘  ║
   ║                                  │ (Private Endpoints / VNet Peering)  ║
   ║  ┌───────────────────────────────▼──────────────────────────────────┐  ║
   ║  │ Data Subnet (10.0.3.0/24) - Private                              │  ║
   ║  │ ├── Azure Cosmos DB (Product Catalog NoSQL)                      │  ║
   ║  │ ├── Azure SQL Database (Order Ledger ACID)                       │  ║
   ║  │ └── Azure Storage Account (Blob / Queue / Files)                 │  ║
   ║  └──────────────────────────────────────────────────────────────────┘  ║
   ╚════════════════════════════════════════════════════════════════════════╝
                                  │ (Telemetry & Logs)
                                  ▼
   ╔════════════════════════════════════════════════════════════════════════╗
   ║  Cross-Cutting Governance & Observability Plane                        ║
   ║  ├── Azure Monitor & Application Insights                              ║
   ║  ├── Microsoft Defender for Cloud (CSPM & Vulnerability Detection)    ║
   ║  ├── Azure Advisor (Performance & Best Practice Optimizer)             ║
   ║  └── Cost Management + Billing (Monthly Budget Alerts)                 ║
   ╚════════════════════════════════════════════════════════════════════════╝
```

---

## 📁 Repository Structure

```text
azure-landing-zone-e2e/
├── .github/
│   └── workflows/
│       ├── 01-infra-landingzone.yml   # IaC Pipeline: terraform fmt, plan, apply
│       └── 02-app-deploy.yml          # App Pipeline: test, docker build, push & deploy
├── infra/                             # Terraform Infrastructure Code
│   ├── main.tf                        # Root Module orchestrating landing zone
│   ├── variables.tf                   # Input parameters
│   ├── outputs.tf                     # Exported endpoints & IDs
│   ├── versions.tf                    # Provider configuration (azurerm, azuread)
│   ├── terraform.tfvars.example       # Example variable inputs
│   └── modules/                       # Reusable Landing Zone modules
│       ├── network/                   # VNet, Subnets, NSGs, Route Tables
│       ├── compute/                   # App Service, Function App, VM
│       ├── data/                      # Azure SQL, Cosmos DB, Storage Account
│       └── governance/                # Log Analytics, App Insights, Budget
├── src/                               # Application Source Code
│   ├── server.js                      # Express.js REST API & Cloud Connections
│   ├── package.json                   # Dependencies & scripts
│   ├── Dockerfile                     # Multi-stage production container
│   ├── public/                        # Customer-facing UI
│   │   └── index.html
│   └── tests/                         # Unit & Health tests
│       └── health.test.js
└── scripts/
    ├── setup-azure-credentials.ps1    # Script to create Entra ID Service Principal
    └── local-deploy.ps1               # Local run script
```

---

## 🚀 Quickstart Guide

### 1. Prerequisites
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated (`az login`)
- [Terraform >= 1.5.0](https://developer.hashicorp.com/terraform/downloads)
- [Node.js >= 20.x](https://nodejs.org/) & [Docker Desktop](https://www.docker.com/products/docker-desktop/)

### 2. Configure Azure Credentials for GitHub Actions
Run the helper PowerShell script to set up your Microsoft Entra ID Service Principal with Contributor permissions:
```powershell
cd scripts
.\setup-azure-credentials.ps1 -SubscriptionId "<YOUR-AZURE-SUBSCRIPTION-ID>"
```
Add the output JSON as a GitHub repository secret named `AZURE_CREDENTIALS`:
- `AZURE_CLIENT_ID`
- `AZURE_CLIENT_SECRET`
- `AZURE_SUBSCRIPTION_ID`
- `AZURE_TENANT_ID`

### 3. Deploy Infrastructure via Terraform (Local or Pipeline)
```powershell
cd infra
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

### 4. Deploy Application
Push your changes to the `main` branch. The GitHub Actions CI/CD pipeline will automatically:
1. Run automated test suites.
2. Build and push the Docker image to Azure Container Registry (ACR).
3. Deploy the container to the newly provisioned Azure App Service.
4. Verify HTTP 200 health check endpoint.

