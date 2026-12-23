# Contoso FinSecure Landing Zone — Axion Systems Platform

> **Architecture Focus:** Regulated FinTech & Petroleum IoT platform with strict 5-tier isolation, PCI-DSS compliance guardrails, and centralized Azure Firewall inspection.

## 🏛️ Landing Zone Network Foundation
![Contoso FinSecure Architecture](./architecture.png)

---

## ⚙️ Axion Systems 3-Tier Application Workload
![Axion 3-Tier Application Architecture](./app.png)

Production-grade, reusable aur **future-expandable** Parent-Child module architecture. Isme **koi alag `output.tf` file use nahi ki gayi hai** (internal outputs are handled inline in `main.tf`).

---

## 🏗️ Parent-Child Architecture Structure

```
c:\devops practice\practice 4.11.26\
│
├── 📂 Root (PARENT Module)
│   ├── architecture.png     # Landing Zone Architecture Blueprint
│   ├── app.png              # Axion 3-Tier Application Architecture
│   ├── providers.tf         # Terraform version & AzureRM provider configuration
│   ├── variables.tf         # Parent input variables & spoke configuration maps
│   ├── terraform.tfvars     # Active CIDRs & FinSecure compliance tags
│   ├── main.tf              # Calls Child modules dynamically (Hub, Spokes, Axion App)
│   └── README.md            # Comprehensive documentation
│
└── 📂 modules/ (CHILD Modules)
    ├── 📁 hub/              # Child 1: Hub VNet, Firewall, Bastion, Gateway Subnet
    │   ├── main.tf
    │   └── variables.tf
    │
    ├── 📁 shared_services/  # Child 2: Key Vault, Log Analytics, Storage GRS, ACR, Automation
    │   ├── main.tf
    │   └── variables.tf
    │
    ├── 📁 spoke/            # Child 3: Generic 5-tier Spoke (Prod, Dev, Test, + Future)
    │   ├── main.tf
    │   └── variables.tf
    │
    └── 📁 axion_app/        # Child 4: Axion 3-Tier App (AGW + React Web + Python API + PostgreSQL)
        ├── main.tf
        └── variables.tf
```

---

## ⚙️ Axion Systems 3-Tier Mapping inside Production Spoke

| Tier | Subnet | Azure Resource | Axion Role | Status / Config |
| :--- | :--- | :--- | :--- | :---: |
| **Ingress** | `snet-agw-waf` (`10.1.1.0/24`) | Azure Application Gateway v2 (`agw-finsecure-prod`) | Public HTTP/S Entry, SSL Offload (`AppGwSslPolicy20220101`), WAF | **Live on Public IP:** `http://20.97.178.247` |
| **Web** | `snet-web` (`10.1.2.0/24`) | Linux VM (`vm-axion-web`) + Nginx | React.js Real-Time Telemetry Dashboard (Reverse proxy `/api/`) | **Active** (`Standard_F1as_v7`, 4GB RAM) |
| **App** | `snet-app` (`10.1.3.0/24`) | Linux VM (`vm-axion-app`) + Python | FastAPI Backend Telemetry Service (Port 8000) | **Active** (`Standard_F1as_v7`, 4GB RAM) |
| **Data** | `snet-data` (`10.1.4.0/24`) | Linux VM (`vm-axion-db`) + PostgreSQL | PostgreSQL DB (`axion_db`) for metrics journal | **Active** (`Standard_F1as_v7`, 4GB RAM) |
| **Security**| Hub Shared Services | Azure Key Vault (`kv-...`) | DB connection strings & VM admin passwords | **Active** (RBAC Enabled) |
| **Firewall**| `AzureFirewallSubnet` (`10.0.1.0/24`) | Azure Firewall + Policy | Central Egress Inspection (`AllowOutboundWebAndDNS`) | **Active** (`10.0.1.4`) |

---

## 🌐 Live Verification & Endpoints

| Endpoint | URL / Target | Description | Expected Output |
| :--- | :--- | :--- | :--- |
| **Web Dashboard** | `http://20.97.178.247/` | Petroleum Refinery IoT Dashboard | Dark-theme real-time Motor/Pump metrics |
| **App Health** | `http://20.97.178.247/api/health` | FastAPI Microservice Health Check | `{"status":"HEALTHY","tier":"App-Backend"}` |
| **Telemetry Stream** | `http://20.97.178.247/api/telemetry` | Live Sensor Metrics (RPM, Temp, Vib) | Live JSON Stream from Refinery Unit 4 |

---

## 🚀 Deployment Commands

```bash
# 1. Login to Azure
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"

# 2. Re-initialize for new Child Module
terraform init

# 3. Plan & Validate
terraform plan

# 4. Deploy Infrastructure & Workload
terraform apply
```
