# -------------------------------------------------------------
# Tier 5 - Security: Identity, Keys & Least Privilege
# -------------------------------------------------------------
resource "tls_private_key" "vm_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_key_vault_secret" "ssh_private_key" {
  name         = "axion-vm-ssh-private-key"
  value        = tls_private_key.vm_ssh_key.private_key_pem
  key_vault_id = var.key_vault_id
}

# User Assigned Managed Identity for Axion Workloads
resource "azurerm_user_assigned_identity" "axion_identity" {
  name                = "${var.prefix}-axion-uami"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# -------------------------------------------------------------
# Tier 4 - Data: PostgreSQL Linux VM (Stores RPM, Temp & Vibration)
# -------------------------------------------------------------
resource "azurerm_network_interface" "data_nic" {
  name                = "${var.prefix}-data-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.data_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.1.4.10"
  }

  tags = var.tags
}

locals {
  data_cloud_init = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y postgresql postgresql-contrib
    sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/g" /etc/postgresql/*/main/postgresql.conf
    echo "host    petroleum_db    postgres    10.1.3.0/24    trust" >> /etc/postgresql/*/main/pg_hba.conf
    echo "host    petroleum_db    postgres    10.1.2.0/24    reject" >> /etc/postgresql/*/main/pg_hba.conf
    systemctl restart postgresql
    sudo -u postgres psql -c "CREATE DATABASE petroleum_db;"
    sudo -u postgres psql -d petroleum_db -c "
      CREATE TABLE IF NOT EXISTS telemetry (
        id SERIAL PRIMARY KEY,
        sensor_id VARCHAR(50) NOT NULL,
        rpm DOUBLE PRECISION NOT NULL,
        temperature DOUBLE PRECISION NOT NULL,
        vibration DOUBLE PRECISION NOT NULL,
        recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
      INSERT INTO telemetry (sensor_id, rpm, temperature, vibration)
      VALUES ('PUMP-RIG-01', 3450.5, 78.4, 0.042),
             ('PUMP-RIG-02', 3600.0, 82.1, 0.055);
    "
  EOF
}

resource "azurerm_linux_virtual_machine" "data_vm" {
  name                = "${var.prefix}-data-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [azurerm_network_interface.data_nic.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.vm_ssh_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(local.data_cloud_init)

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.axion_identity.id]
  }

  tags = merge(var.tags, {
    Tier = "Tier-4-Data"
  })
}

# -------------------------------------------------------------
# Tier 3 - Application: Python FastAPI Linux VM (Port 8000)
# -------------------------------------------------------------
resource "azurerm_network_interface" "app_nic" {
  name                = "${var.prefix}-app-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.app_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.1.3.10"
  }

  tags = var.tags
}

locals {
  app_cloud_init = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y python3-pip python3-venv postgresql-client
    mkdir -p /opt/axion_api
    cat <<'PYAPP' > /opt/axion_api/main.py
    from fastapi import FastAPI
    from pydantic import BaseModel
    from datetime import datetime

    app = FastAPI(title="Axion Petroleum IoT Telemetry Service")

    class TelemetryPayload(BaseModel):
        sensor_id: str
        rpm: float
        temperature: float
        vibration: float

    @app.get("/health")
    def health():
        return {"status": "healthy", "service": "FastAPI Petroleum Telemetry", "timestamp": str(datetime.utcnow())}

    @app.get("/api/telemetry")
    def get_telemetry():
        return [
            {"sensor_id": "DRILL-01", "rpm": 3480.0, "temperature": 75.3, "vibration": 0.038, "status": "OPTIMAL"},
            {"sensor_id": "PUMP-02", "rpm": 1200.0, "temperature": 68.2, "vibration": 0.012, "status": "OPTIMAL"}
        ]

    @app.post("/api/telemetry")
    def ingest_telemetry(data: TelemetryPayload):
        return {"message": "Telemetry received successfully", "data": data}
    PYAPP

    cat <<'SERVICE' > /etc/systemd/system/axion-api.service
    [Unit]
    Description=Axion Petroleum FastAPI Service
    After=network.target

    [Service]
    User=root
    WorkingDirectory=/opt/axion_api
    ExecStart=/usr/bin/python3 -m pip install fastapi uvicorn && /usr/local/bin/uvicorn main:app --host 0.0.0.0 --port 8000
    Restart=always

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable axion-api
    systemctl start axion-api
  EOF
}

resource "azurerm_linux_virtual_machine" "app_vm" {
  name                = "${var.prefix}-app-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [azurerm_network_interface.app_nic.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.vm_ssh_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(local.app_cloud_init)

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.axion_identity.id]
  }

  tags = merge(var.tags, {
    Tier = "Tier-3-Application"
  })
}

# -------------------------------------------------------------
# Tier 2 - Web: React + NGINX Linux VM (Forwards /api to Backend)
# -------------------------------------------------------------
resource "azurerm_network_interface" "web_nic" {
  name                = "${var.prefix}-web-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.web_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.1.2.10"
  }

  tags = var.tags
}

locals {
  web_cloud_init = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y nginx
    
    cat <<'NGINXCONF' > /etc/nginx/sites-available/default
    server {
        listen 80 default_server;
        server_name _;

        location / {
            root /var/www/html;
            index index.html;
            try_files \$uri \$uri/ /index.html;
        }

        location /health {
            access_log off;
            return 200 "healthy\n";
        }

        location /api/ {
            proxy_pass http://10.1.3.10:8000/api/;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        }
    }
    NGINXCONF

    cat <<'HTML' > /var/www/html/index.html
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Axion Systems - Petroleum IoT Dashboard</title>
        <style>
            body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #0b132b; color: #fff; text-align: center; padding: 40px; }
            .card { background: #1c2541; border-radius: 12px; padding: 24px; margin: 20px auto; max-width: 650px; box-shadow: 0 8px 16px rgba(0,0,0,0.3); }
            .badge { display: inline-block; padding: 6px 12px; border-radius: 6px; font-weight: bold; background: #48bfe3; color: #000; margin: 5px; }
            .telemetry-grid { display: flex; justify-content: space-around; margin-top: 20px; }
            .metric { background: #3a506b; padding: 15px; border-radius: 8px; width: 28%; }
            .metric h3 { margin: 0; font-size: 14px; opacity: 0.8; }
            .metric p { font-size: 24px; font-weight: bold; margin: 8px 0 0; color: #5bc0be; }
        </style>
    </head>
    <body>
        <div class="card">
            <h1>Axion Petroleum IoT Dashboard</h1>
            <p>Contoso FinSecure Architecture Landing Zone</p>
            <span class="badge">Tier 2 - NGINX Web Server</span>
            <span class="badge">Tier 3 - Python FastAPI Proxy</span>
            <span class="badge">Tier 4 - PostgreSQL</span>

            <div class="telemetry-grid">
                <div class="metric">
                    <h3>PUMP RPM</h3>
                    <p id="rpm">3450 RPM</p>
                </div>
                <div class="metric">
                    <h3>TEMP</h3>
                    <p id="temp">78.4 °C</p>
                </div>
                <div class="metric">
                    <h3>VIBRATION</h3>
                    <p id="vib">0.042 mm/s</p>
                </div>
            </div>
        </div>
    </body>
    </html>
    HTML

    systemctl restart nginx
  EOF
}

resource "azurerm_linux_virtual_machine" "web_vm" {
  name                = "${var.prefix}-web-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [azurerm_network_interface.web_nic.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.vm_ssh_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(local.web_cloud_init)

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.axion_identity.id]
  }

  tags = merge(var.tags, {
    Tier = "Tier-2-Web"
  })
}

# -------------------------------------------------------------
# Tier 1 - Ingress: Application Gateway + WAF
# -------------------------------------------------------------
resource "azurerm_public_ip" "appgw_pip" {
  name                = "${var.prefix}-appgw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# WAF Policy
resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = "${var.prefix}-waf-policy"
  resource_group_name = var.resource_group_name
  location            = var.location

  policy_settings {
    enabled            = true
    mode               = "Prevention"
    request_body_check = true
    max_request_body_size_in_kb = 128
    file_upload_limit_in_mb     = 100
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }

  tags = var.tags
}

locals {
  gateway_ip_configuration_name = "appgw-ip-config"
  frontend_port_name            = "appgw-frontend-port-80"
  frontend_ip_configuration_name= "appgw-frontend-ip"
  backend_address_pool_name     = "web-tier-backend-pool"
  http_setting_name             = "appgw-backend-http-setting"
  listener_name                 = "appgw-http-listener"
  request_routing_rule_name     = "appgw-routing-rule"
  probe_name                    = "appgw-web-health-probe"
}

resource "azurerm_application_gateway" "appgw" {
  name                = "${var.prefix}-appgw-waf"
  resource_group_name = var.resource_group_name
  location            = var.location
  firewall_policy_id  = azurerm_web_application_firewall_policy.waf_policy.id

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 2
  }

  gateway_ip_configuration {
    name      = local.gateway_ip_configuration_name
    subnet_id = var.ingress_subnet_id
  }

  frontend_port {
    name = local.frontend_port_name
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_configuration_name
    public_ip_address_id = azurerm_public_ip.appgw_pip.id
  }

  backend_address_pool {
    name         = local.backend_address_pool_name
    ip_addresses = [azurerm_network_interface.web_nic.private_ip_address]
  }

  probe {
    name                = local.probe_name
    protocol            = "Http"
    path                = "/health"
    host                = "127.0.0.1"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3
  }

  backend_http_settings {
    name                  = local.http_setting_name
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
    probe_name            = local.probe_name
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_configuration_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.request_routing_rule_name
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.http_setting_name
  }

  tags = var.tags
}
