# Enterprise Azure App Registration & Service Principal Credential Expiry Monitoring Automation

Enterprise-grade automated solution to monitor, detect, deduplicate, and alert on expiring Azure Entra ID (App Registration / Service Principal) Client Secrets and Certificates within a 15-day window.

---

## 🌟 Key Capabilities
- **Daily Automated Execution:** Runs at scheduled time (e.g. 06:00 UTC) via Serverless Azure Logic App.
- **Zero-Secret Authentication:** Managed Identity with least-privilege `Application.Read.All` on Microsoft Graph API.
- **Targeted Notification Cadence:** Alerts triggered on milestone days: **15, 7, 3, and 1 day** remaining.
- **Intelligent Deduplication:** Prevents ticket flooding using composite key: `ApplicationId + CredentialId + ExpiryDate`.
- **Multi-Channel Alerting:**
  - **ServiceNow:** Auto-creates and updates Incident records via ServiceNow REST Table API.
  - **Microsoft Teams:** Posts interactive, actionable Adaptive Cards v1.4.
  - **Email (Outlook / Exchange):** Sends branded HTML alerts to Application Owners & Distribution Lists.
- **Centralized Secrets:** ServiceNow API tokens and credentials secured in Azure Key Vault.
- **Enterprise Observability:** Diagnostic telemetry streaming to Azure Log Analytics Workspace.
- **Infrastructure as Code:** 100% automated Terraform provisioning.

---

## 📂 Project Structure

```text
.
├── README.md                           # Main Project Overview & Architecture Guide
├── terraform/                          # Infrastructure as Code (Terraform)
│   ├── main.tf                         # Complete Azure Resources (RG, LAW, KV, Managed Identity, Logic App)
│   ├── variables.tf                    # Configurable parameters (Region, URLs, DLs)
│   ├── outputs.tf                      # Exported Resource IDs, Principals & Endpoints
│   └── terraform.tfvars.example        # Sample environment values
├── logic-app/
│   └── workflow.json                   # Production Workflow Definition Language (WDL)
├── scripts/
│   ├── deploy.ps1                      # Automated deployment wrapper
│   ├── grant-graph-permissions.ps1     # Entra ID Microsoft Graph permission assignment
│   └── test-mock-expiries.ps1          # Test harness to create mock apps & secrets
└── docs/
    ├── ARCHITECTURE.md                 # HLD, LLD, Data Flow & Mermaid Diagrams
    └── DEPLOYMENT_GUIDE.md             # Beginner-friendly step-by-step setup guide
```

---

## 🚀 Quick Start (Deployment in 3 Steps)

### Step 1: Clone & Configure Variables
Navigate to the `terraform/` folder and copy the example variables file:
```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
```
Update `terraform.tfvars` with your ServiceNow instance, Teams Webhook URL, and target DL.

### Step 2: Authenticate to Azure
```powershell
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### Step 3: Run Deployment Script
```powershell
cd ../scripts
.\deploy.ps1
```
Or directly via Terraform:
```powershell
cd ../terraform
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

---

## 📊 Architecture Diagram

```mermaid
flowchart TD
    REC["Recurrence Trigger<br/>Daily 06:00 UTC"] --> LA["Azure Logic App<br/>la-appmon-prod-100"]
    
    subgraph Security ["Identity & Key Management"]
        MI["Managed Identity<br/>id-appmon-prod-scanner"]
        KV[("Azure Key Vault<br/>kv-appmon-prod-100")]
    end
    
    subgraph DataPlane ["Identity Scanning"]
        GRAPH["Microsoft Graph API<br/>/v1.0/applications"]
    end
    
    subgraph Alerts ["Incident Management & Comms"]
        SNOW["ServiceNow REST API<br/>Table: incident"]
        TEAMS["Microsoft Teams<br/>Adaptive Card Webhook"]
        EMAIL["Office 365 Exchange<br/>Owner & DL Email"]
    end
    
    subgraph Observability ["Telemetry"]
        LAW[("Log Analytics Workspace<br/>law-appmon-prod-100")]
    end
    
    LA -->|Read ServiceNow Credentials| KV
    MI -.->|Authenticates| LA
    LA -->|Query 100 Apps & Keys| GRAPH
    LA -->|Deduplicate & Create Incident| SNOW
    LA -->|Post Adaptive Card Alert| TEAMS
    LA -->|Send Expiry Email| EMAIL
    LA -.->|Audit Logs & Metrics| LAW
```

---

## 🛡️ Expiry & Deduplication Logic

### Expiry Day Calculation
$$\text{RemainingDays} = \lfloor \frac{\text{CredentialEndDate} - \text{CurrentUtcDate}}{86400 \text{ seconds}} \rfloor$$

### Alerting Triggers
Alerts and Incident operations execute only when:
1. $0 \le \text{RemainingDays} \le 15$
2. $\text{RemainingDays} \in \{15, 7, 3, 1\}$

### Deduplication Strategy
Before creating an incident, the system queries ServiceNow using:
```text
correlation_id = <ApplicationId>_<CredentialKeyId>_<ExpiryDate_YYYYMMDD>
sysparm_query  = correlation_id=<DeduplicationKey>^stateNOT IN6,7
```
- If an active incident exists: **Updates existing ticket work notes** without creating a duplicate.
- If no active incident exists: **Creates a new Incident** and dispatches Teams & Email notifications.

---

## 📄 License & Maintainers
Maintained by Enterprise Cloud Architecture & DevSecOps Platform Engineering.

