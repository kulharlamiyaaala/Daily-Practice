# Modular Azure Architecture with Generic Config

This repository implements the complete Azure architecture shown in your diagram using a **modular Terraform architecture** driven by a **generic configuration** (`terraform.tfvars`).

---

## 📐 Architecture Overview

```
                          ┌────────────────────────────────────────────────────────┐
                          │               Resource Group (Generic)                │
                          └────────────────────────────────────────────────────────┘
                                    │                                    │
                                    ▼                                    ▼
       ┌─────────────────────────────────────────┐      ┌─────────────────────────────────────────┐
       │   Spoke VNet (10.143.0.0/16)            │      │   Hub VNet (10.124.0.0/16)              │
       │                                         │      │                                         │
       │   ┌───────────────────────────────────┐ │      │   ┌───────────────────────────────────┐ │
       │   │ VM Subnet (10.143.0.0/24)         │ │◄────►│   │ PE Subnet (10.124.2.0/24)         │ │
       │   │                                   │ │Peering   │                                   │ │
       │   │  🖥️ Client VM (10.143.0.4)        │ │      │   │  🔌 Private Endpoint (10.124.2.4) │ │
       │   └───────────────────────────────────┘ │      │   └─────────────────▲─────────────────┘ │
       └────────────────────▲────────────────────┘      └─────────────────────┼───────────────────┘
                            │                                                 │
                            │             Private DNS Zone                    │
                            │   (privatelink.blob.core.windows.net)           │
                            └────────────────────▲────────────────────────────┘
                                                 │
                                                 │ Attached to
                                                 ▼
                                     ┌──────────────────────┐
                                     │ Azure Storage Account│
                                     │ (distorage654321)    │
                                     │   └─ blob container  │
                                     └──────────────────────┘
```

---

## 🎯 Implementation of Your 8 Diagram Steps

| Step in Diagram | Requirement | Terraform Implementation |
|---|---|---|
| **1. Ek RG banaenge** | Create 1 Resource Group | `modules/resource_group` creates `azurerm_resource_group`. |
| **2. Usme 2 Vnet Banaenge** | Create 2 VNets (`10.143.0.0/16` & `10.124.0.0/16`) | `modules/vnet` runs over `var.vnets` dynamically. |
| **3. Pehla vnet me VM banega** | Subnet `10.143.0.0/24` + Linux VM | `modules/virtual_machine` creates NIC, NSG, PIP, and Ubuntu VM. |
| **4. Dono Vnet ko peering karenge** | Bidirectional VNet peering | `modules/vnet_peering` connects Spoke ↔ Hub. |
| **5. PE Subnet me Private Endpoint** | Connect PE (`10.124.2.4`) to Storage Account | `modules/private_endpoint` attaches PE in `10.124.2.0/24` to Storage blob. |
| **6. Private access to blob** | Access blob privately via Private IP | Public network access is disabled on Storage (`public_network_access_enabled = false`). |
| **7. VM se nslookup test karenge** | Test DNS resolution before access | Verification steps included below. |
| **8. DNS Zone banake map karenge** | Fix `distorage654321.blob.core.windows.net` resolution | `modules/private_dns_zone` creates `privatelink.blob.core.windows.net`, links both VNets, and registers A-record automatically via `private_dns_zone_group`. |

---

## 📁 Repository Structure

```
.
├── main.tf                  # Root orchestration calling all modules
├── variables.tf             # Input variables schema
├── terraform.tfvars         # Generic configuration parameters
├── versions.tf              # Terraform & AzureRM version constraints
├── providers.tf             # AzureRM provider configuration
├── README.md                # Documentation & Architecture guide
│
└── modules/
    ├── resource_group/      # Reusable RG module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── vnet/                # Reusable VNet & dynamic Subnet module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── vnet_peering/        # Reusable bidirectional VNet Peering module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── virtual_machine/     # Generic Linux VM with NIC, NSG & Public IP
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── storage_account/     # Generic Storage Account + Blob Containers
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── private_endpoint/    # Generic Private Endpoint with DNS Zone Group
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    └── private_dns_zone/    # Generic Private DNS Zone with VNet Links
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## ⚙️ Generic Configuration (`terraform.tfvars`)

All parameters are decoupled from the modules:

```hcl
location            = "eastus"
resource_group_name = "rg-peering-privatelink-demo"

# Generic map of VNets and subnets
vnets = {
  "spoke-vnet" = {
    address_space = ["10.143.0.0/16"]
    subnets = {
      "vm-subnet" = {
        address_prefixes = ["10.143.0.0/24"]
      }
    }
  }

  "hub-vnet" = {
    address_space = ["10.124.0.0/16"]
    subnets = {
      "pe-subnet" = {
        address_prefixes = ["10.124.2.0/24"]
      }
    }
  }
}

# VM in Spoke VNet
vm_config = {
  name                 = "vm-client-01"
  vnet_key             = "spoke-vnet"
  subnet_key           = "vm-subnet"
  size                 = "Standard_B1s"
  admin_username       = "azureuser"
  admin_password       = "AzureP@ssw0rd2026!"
  admin_ssh_public_key = null
  enable_public_ip     = true
  create_nsg           = true
  static_private_ip    = "10.143.0.4"
}

# Storage Account
storage_config = {
  name                          = "distorage654321" # Must be globally unique
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false             # Strictly private
  containers                    = ["blob-container"]
}

# Private Endpoint in Hub PE Subnet
private_endpoint_config = {
  name              = "pe-storage-blob"
  vnet_key          = "hub-vnet"
  subnet_key        = "pe-subnet"
  subresource_names = ["blob"]
  static_private_ip = "10.124.2.4"
}

dns_zone_name = "privatelink.blob.core.windows.net"
```

---

## 🚀 Deployment Instructions

### 1. Azure Authentication
Ensure you are logged into Azure CLI:
```bash
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 2. Initialize Terraform
```bash
terraform init
```

### 3. Review Plan
```bash
terraform plan
```

### 4. Apply
```bash
terraform apply
```

---

## 🧪 Testing & Verification (Steps 7 & 8)

Once the deployment completes:

1. **SSH into the VM** using its Public IP:
   ```bash
   ssh azureuser@<VM_PUBLIC_IP>
   ```

2. **Verify DNS Resolution** (Resolves to Private IP `10.124.2.4`):
   ```bash
   nslookup distorage654321.blob.core.windows.net
   ```
   *Output will show:*
   ```text
   Server:         127.0.0.53
   Address:        127.0.0.53#53

   Non-authoritative answer:
   distorage654321.blob.core.windows.net   canonical name = distorage654321.privatelink.blob.core.windows.net.
   Name:   distorage654321.privatelink.blob.core.windows.net
   Address: 10.124.2.4
   ```

3. **Verify Connectivity**:
   ```bash
   curl -I https://distorage654321.blob.core.windows.net
   ```
