# nextops-infra

Terraform infrastructure for **dev**, **qa**, and **prod** environments on Azure using parent/child modules and `for_each` maps.

## Structure

- `modules/network/` — Creates `azurerm_virtual_network` and loops over `var.subnets` with `for_each`.
- `modules/linux_vm/` — Creates `azurerm_network_interface` and `azurerm_linux_virtual_machine`.
- `environments/{dev,qa,prod}/` — Environment root (parent) configurations with non-overlapping CIDRs (`10.10.0.0/16`, `10.20.0.0/16`, `10.30.0.0/16`).

## Usage

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

> Before applying, replace the placeholder `ssh_public_key` in `terraform.tfvars` with your real SSH public key (or pass `-var="ssh_public_key=$(cat ~/.ssh/id_rsa.pub)"`).
