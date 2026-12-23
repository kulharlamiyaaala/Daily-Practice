# ============================================================
# terraform.tfvars  — Edit before running terraform apply
# ============================================================

prefix              = "myapp"
resource_group_name = "myapp-prod-rg"
location            = "East US"

tags = {
  Environment = "Production"
  Project     = "MyApp"
  ManagedBy   = "Terraform"
  Incident    = "P1-resolved"
}

# ── Networking ───────────────────────────────────────────────
vnet_address_space    = "10.0.0.0/16"
frontend_subnet_cidr  = "10.0.1.0/24"
backend_subnet_cidr   = "10.0.2.0/24"
database_subnet_cidr  = "10.0.3.0/24"
bastion_subnet_cidr   = "10.0.4.0/26"
backend_lb_private_ip = "10.0.2.10"

# ── DNS ──────────────────────────────────────────────────────
# Replace with your actual domain
dns_zone_name = "myapp.example.com"

# ── VM Config ────────────────────────────────────────────────
frontend_vm_size = "Standard_D2s_v3"
backend_vm_size  = "Standard_D4s_v3"
admin_username   = "azureuser"

# IMPORTANT: Replace with your actual SSH public key
ssh_public_key = "ssh-rsa AAAA...your-public-key-here... user@host"

# ── Database ─────────────────────────────────────────────────
db_admin_username = "pgadmin"
# IMPORTANT: Use a strong password or store in Azure Key Vault
db_admin_password = "ChangeMe!SuperSecure@2024"
db_name           = "appdb"
db_sku_name       = "GP_Standard_D4s_v3"

