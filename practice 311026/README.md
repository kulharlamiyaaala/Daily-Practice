# Enterprise Azure Hub-and-Spoke Cloud Architecture (IaC)

This repository contains a modular, production-ready **Terraform** configuration implementing the enterprise Azure cloud architecture depicted in the architecture reference diagram.

---

## 🏛️ Architecture Overview

```
                                  [ Internet / Users ]
                                           │
                       ┌───────────────────┴───────────────────┐
                       ▼                                       ▼
            [ Azure Edge Services ]                   [ On-Premises Datacenter ]
         • Azure Front Door (Anycast)               • Customer Edge (CE) Router
         • Global WAF & CDN                         • Users / Infrastructure
         • DDoS Network Protection                             │
                       │                                       │ (IPsec / ExpressRoute)
                       │                                       ▼
                       │                   ┌──────────────────────────────────────────────┐
                       │                   │         Azure Hub VNet (10.0.0.0/16)         │
                       │                   │  • Gateway Subnet (10.0.2.0/24)              │
                       │                   │    - VPN Gateway (S2S IPsec)                 │
                       │                   │    - ExpressRoute Gateway                    │
                       │                   │  • AzureFirewallSubnet (10.0.1.0/26)         │
                       │                   │    - Azure Firewall / NVA (10.0.1.4)         │
                       │                   │  • AzureBastionSubnet (10.0.3.0/26)          │
                       │                   │    - Azure Bastion Host (PaaS)               │
                       │                   │  • Management Subnet (10.0.0.0/24)           │
                       │                   │    - Secure Jump Box VM                      │
                       │                   │  • Azure DNS & Private DNS Zones             │
                       │                   └──────┬───────────────────────────────┬───────┘
                       │                          │ (VNet Peering + UDR)          │
                       ▼                          ▼                               ▼
       ┌───────────────────────────────┐           ┌─────────────────────────────────────┐
       │   Spoke VNet - Prod (10.1.0.0/16) │       │     Spoke VNet - Dev (10.2.0.0/16)  │
       ├───────────────────────────────┤           ├─────────────────────────────────────┤
       │ • Application Gateway + WAF   │           │ • Application Gateway + WAF         │
       │ • Public Subnet (10.1.1.0/24) │           │ • Web Subnet (10.2.1.0/24) [ASG:Web]│
       │   - Public Load Balancer      │           │ • App Subnet (10.2.2.0/24) [ASG:App]│
       │ • Web Subnet (10.1.2.0/24)    │           │ • Data Subnet (10.2.3.0/24)[ASG:Data│
       │   - Web VMs (ASG: Web)        │           └─────────────────────────────────────┘
       │ • App Subnet (10.1.3.0/24)    │
       │   - App VMs (ASG: App)        │           ┌─────────────────────────────────────┐
       │   - Internal Load Balancer    │           │           Shared Services           │
       │ • Data Subnet (10.1.4.0/24)   │           ├─────────────────────────────────────┤
       │   - SQL Instances (ASG: Data) │           │ • Central Log Analytics Workspace   │
       │ • Private Endpoints Subnet    │           │ • Microsoft Sentinel (SIEM)         │
       │   - Azure Storage Account     │           │ • Recovery Services / Backup Vault  │
       │   - Azure SQL Database        │           │ • Update Management / Automation    │
       │   - Azure Key Vault           │           │ • Central Key Vault                 │
       └───────────────────────────────┘           └─────────────────────────────────────┘
```

---

## 📊 IP Addressing & Subnet Planning

| Virtual Network | Subnet Name | CIDR Prefix | Purpose / Attached Resources |
|---|---|---|---|
| **Hub VNet** (`10.0.0.0/16`) | `snet-management` | `10.0.0.0/24` | Management Jump Box VM, administrative tools |
| | `AzureFirewallSubnet` | `10.0.1.0/26` | Azure Firewall (Standard/Premium), Next-hop `10.0.1.4` |
| | `GatewaySubnet` | `10.0.2.0/24` | S2S VPN Gateway (IPsec) & ExpressRoute Gateway |
| | `AzureBastionSubnet` | `10.0.3.0/26` | Azure Bastion PaaS (RDP/SSH without public IPs) |
| **Spoke VNet - Prod** (`10.1.0.0/16`) | `snet-appgw` | `10.1.0.0/24` | Application Gateway v2 + WAF (SSL offload, Layer 7) |
| | `snet-public` | `10.1.1.0/24` | Public Load Balancer (Layer 4 traffic distribution) |
| | `snet-web` | `10.1.2.0/24` | Web Tier VMs attached to `asg-web-prod` |
| | `snet-app` | `10.1.3.0/24` | App Tier VMs attached to `asg-app-prod`, Internal LB |
| | `snet-data` | `10.1.4.0/24` | Database instances attached to `asg-data-prod` |
| | `snet-private-endpoints` | `10.1.5.0/24` | Private Endpoints: Storage, SQL DB, Key Vault |
| **Spoke VNet - Dev** (`10.2.0.0/16`) | `snet-appgw` | `10.2.0.0/24` | Dev Application Gateway + WAF |
| | `snet-web` | `10.2.1.0/24` | Dev Web Tier VMs (`asg-web-dev`) |
| | `snet-app` | `10.2.2.0/24` | Dev App Tier VMs (`asg-app-dev`) |
| | `snet-data` | `10.2.3.0/24` | Dev Data/SQL Tier (`asg-data-dev`) |

---

## 🛡️ Security Layers (Defense-in-Depth)

As marked in the architecture specification, this deployment implements **8 Security Layers**:

1. **Azure Edge (Global Layer)**:
   - **Azure Front Door**: Global Anycast routing, edge caching (CDN), and DDoS protection.
   - **Front Door WAF**: Managed OWASP rules and Bot protection inspecting requests at the edge.
2. **Central Firewall / NVA (Perimeter Layer)**:
   - **Azure Firewall**: Centralized stateful packet inspection, FQDN filtering, threat intelligence, and egress SNAT.
3. **Subnet & NIC Network Security Groups (Network Layer)**:
   - Stateful NSGs filtering traffic at both subnet and NIC levels. Default deny inbound from Internet for all internal tiers.
4. **Application Security Groups - ASGs (Micro-segmentation Layer)**:
   - Logical grouping of NICs (`ASG: Web`, `ASG: App`, `ASG: Data`) allowing granular firewall rules without hardcoding IP addresses.
5. **Private Endpoints & Private Link (Data Access Layer)**:
   - Access to PaaS resources (Azure Storage, Azure SQL Database, Key Vault) securely over internal private IP addresses in `snet-private-endpoints`. Public access disabled.
6. **Microsoft Entra ID / Conditional Access / MFA (Identity Layer)**:
   - Role-based and identity-based access control with Conditional Access and Multi-Factor Authentication.
7. **Azure RBAC & Privileged Identity Management (Governance Layer)**:
   - Strict principle of least privilege across subscriptions and resource groups.
8. **Microsoft Defender for Cloud & Microsoft Sentinel (Detection & Response Layer)**:
   - **Microsoft Sentinel**: Central SIEM/SOAR workspace ingesting audit logs and threat alerts.
   - **Defender for Cloud**: Real-time CSPM and workload protection for VMs, Key Vault, Storage, and SQL.

---

## 🚦 Traffic Flows Explained

### 1. Inbound Public Traffic (Internet -> Web Application)
1. **User** issues HTTPS request to the application domain.
2. Request hits **Azure Front Door (Global Anycast)** at the nearest edge PoP.
3. **Azure Edge WAF** inspects the request for OWASP threats and SQL injection.
4. Clean traffic routes across Microsoft's global backbone to the **Spoke Application Gateway (+ WAF)**.
5. Application Gateway terminates SSL, inspects Layer 7 rules, and load-balances to the **Web Tier VMs** (`ASG: Web`).
6. Web Tier calls backend services via the **Internal Load Balancer** in the App Subnet (`ASG: App`).
7. App Tier queries the database (`ASG: Data`) or accesses Azure PaaS services via **Private Endpoints**.

### 2. Hybrid Connectivity (On-Premises -> Azure Cloud)
1. Users or servers in the on-premises datacenter connect through the **Customer Edge (CE) Router/Firewall**.
2. Traffic travels over either:
   - **Site-to-Site VPN** (IPsec tunnel over the Internet into Virtual Network Gateway in `GatewaySubnet`).
   - **ExpressRoute** (Dedicated private high-speed fiber connection into ExpressRoute Gateway).
3. The **GatewaySubnet Route Table (UDR)** directs incoming traffic to the **Azure Firewall** (`10.0.1.4`) for deep packet inspection before forwarding into Spoke VNets.

### 3. Outbound Internet / Egress Traffic
1. Workloads in Spoke VNets have a User Defined Route (**UDR**) with `0.0.0.0/0` -> Next Hop: `10.0.1.4` (Azure Firewall).
2. Azure Firewall evaluates application and network rules, performs SNAT using its public IP, and logs outbound sessions to **Microsoft Sentinel**.

### 4. Administrative Access (No Public IPs on Workloads)
1. System administrators connect using **Azure Bastion** (browser-based HTML5 TLS tunnel).
2. Admins securely log in to the **Management Jump Box VM** (`10.0.0.0/24`) or directly connect to internal Web, App, and Data VMs via SSH / RDP over private IP addresses.

---

## 📁 Repository Structure

```
.
├── providers.tf                     # Provider versions (azurerm, random) and feature flags
├── variables.tf                     # Top-level input variables with defaults matching diagram
├── main.tf                          # Root module orchestrating all tiers and services
├── outputs.tf                       # Connection strings, IPs, endpoints, and resource IDs
├── terraform.tfvars.example         # Example variable values for deployment
├── README.md                        # Complete architecture and operation documentation
└── modules/
    ├── shared_services/             # Log Analytics, Sentinel, RSV Backup, Automation, Key Vault
    ├── hub_networking/              # Hub VNet, Firewall, Bastion, VPN & ER Gateways, Jumpbox, DNS
    ├── spoke_networking/            # Spoke VNet, Subnets, NSGs, ASGs, UDRs, Peerings, ILB, Pub LB
    ├── workloads_and_paas/          # App Gateway + WAF, Web/App/Data VMs, PaaS Private Endpoints
    ├── edge_services/               # Azure Front Door, Edge WAF, CDN, DDoS Protection Plan
    └── security_governance/         # Defender for Cloud, Azure Policies, Compliance auditing
```

---

## 🚀 Quickstart Deployment

### 1. Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (`az`)
- An active Azure subscription with Owner or Contributor + User Access Administrator permissions

### 2. Login to Azure
```bash
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 3. Configure Input Variables
Create a `terraform.tfvars` file based on the example:
```bash
copy terraform.tfvars.example terraform.tfvars
```
Edit `terraform.tfvars` to supply your:
- `subscription_id`
- `tenant_id`
- `admin_password`
- Desired Azure region (`location`)

### 4. Initialize and Deploy
```bash
# Initialize Terraform
terraform init

# Review execution plan
terraform plan -out=tfplan

# Apply configuration
terraform apply tfplan
```

### 5. Accessing Resources
Once deployment completes, the outputs will display:
- **`azure_frontdoor_url`**: Entry point for end-user web traffic.
- **`azure_firewall_private_ip`**: The central firewall inspection IP (`10.0.1.4`).
- **`spoke_prod_application_gateway_ip`**: Public frontend IP of the Prod Application Gateway.
- **`jumpbox_private_ip`**: Private IP for remote administrative access via Azure Bastion.
- **`log_analytics_workspace_id`**: Resource ID for Sentinel SIEM queries and monitoring.

