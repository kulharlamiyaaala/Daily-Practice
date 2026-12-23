# nextops-infra

Terraform infrastructure for **NextOps** across `dev`, `qa`, and `prod` environments on Microsoft Azure.

## Structure

- `modules/azurerm_resource_group` — Azure Resource Group
- `modules/azurerm_virtual_network` — Azure Virtual Network (`vnet-nextops-<env>`)
- `modules/azurerm_subnet` — Frontend Subnet (`frontend-subnet`)
- `modules/azurerm_linux_virtual_machine` — Linux VM (`vm-nextops-<env>`), Public IP, NIC, Network Security Group (ports **80** HTTP and **22** SSH), and `custom_data` to install and start **Nginx** on creation (`sudo apt update -y && sudo apt install nginx -y`)
- `environments/{dev,qa,prod}` — Environment-specific configurations
- `azure-pipelines.yml` — Git Flow CI/CD pipeline (`develop` → Dev, `release/*` & `hotfix/*` → QA, `main` → Prod)

## Usage

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```
