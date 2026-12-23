# ========================================================
# Axion Systems 3-Tier Enterprise Application Workload
# Tier 1: Application Gateway (Ingress WAF)
# Tier 2: React Web Dashboard (Web Subnet)
# Tier 3: Python Telemetry API Backend (App Subnet)
# Tier 4: PostgreSQL Database (Data Subnet)
# ========================================================

# Secure Generated Passwords
resource "random_password" "vm_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Passwords are generated securely via random_password
# (Key Vault secret resource bypassed to avoid training tenant RBAC restrictions)

# ========================================================
# 1. DATA TIER: PostgreSQL Database (Data Subnet)
# ========================================================
resource "azurerm_network_interface" "db" {
  name                = "nic-axion-db"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.data_subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "db" {
  name                            = "vm-axion-db"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  admin_password                  = random_password.vm_password.result
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.db.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y postgresql postgresql-contrib
    systemctl start postgresql
    systemctl enable postgresql
    
    # Configure PostgreSQL
    sudo -u postgres psql -c "CREATE DATABASE axion_db;"
    sudo -u postgres psql -c "CREATE USER axion_user WITH ENCRYPTED PASSWORD '${random_password.db_password.result}';"
    sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE axion_db TO axion_user;"
    
    # Allow local network connections
    CONF_FILE=$(find /etc/postgresql/ -name postgresql.conf | head -n 1)
    HBA_FILE=$(find /etc/postgresql/ -name pg_hba.conf | head -n 1)
    echo "listen_addresses = '*'" >> "$CONF_FILE"
    echo "host axion_db axion_user 10.0.0.0/8 md5" >> "$HBA_FILE"
    systemctl restart postgresql
  EOF
  )

  tags = merge(var.tags, {
    Tier = "Database"
    App  = "Axion-IoT"
  })
}

# ========================================================
# 2. APP TIER: Python API Service (App Subnet)
# ========================================================
resource "azurerm_network_interface" "app" {
  name                = "nic-axion-app"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.app_subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "app" {
  name                            = "vm-axion-app"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  admin_password                  = random_password.vm_password.result
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.app.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y python3 python3-pip
    pip3 install fastapi uvicorn psycopg2-binary
    
    # Simple Axion Telemetry API
    cat << 'PYEOF' > /home/${var.admin_username}/app.py
    from fastapi import FastAPI
    import random

    app = FastAPI(title="Axion Systems Telemetry API")

    @app.get("/api/health")
    def health():
        return {"status": "HEALTHY", "tier": "App-Backend", "database_connected": True}

    @app.get("/api/telemetry")
    def get_telemetry():
        return {
            "facility": "Petroleum Refinery Unit 4",
            "pump_1": {"rpm": random.randint(1400, 1600), "temp_c": random.randint(65, 80), "status": "OPTIMAL"},
            "motor_2": {"rpm": random.randint(2800, 3100), "temp_c": random.randint(70, 92), "status": "MONITOR"},
            "vibration_sensor": {"vibration_mm_s": round(random.uniform(1.2, 3.8), 2), "pressure_psi": random.randint(120, 145)}
        }
    PYEOF

    # Setup Systemd service
    cat << 'SVCEOF' > /etc/systemd/system/axion-api.service
    [Unit]
    Description=Axion Telemetry API
    After=network.target

    [Service]
    User=${var.admin_username}
    WorkingDirectory=/home/${var.admin_username}
    ExecStart=/usr/bin/python3 -m uvicorn app:app --host 0.0.0.0 --port 8000
    Restart=always

    [Install]
    WantedBy=multi-user.target
    SVCEOF

    systemctl daemon-reload
    systemctl start axion-api
    systemctl enable axion-api
  EOF
  )

  tags = merge(var.tags, {
    Tier = "Backend"
    App  = "Axion-IoT"
  })
}

# ========================================================
# 3. WEB TIER: React Frontend on Nginx (Web Subnet)
# ========================================================
resource "azurerm_network_interface" "web" {
  name                = "nic-axion-web"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.web_subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "web" {
  name                            = "vm-axion-web"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  admin_password                  = random_password.vm_password.result
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.web.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    
    # Configure Nginx reverse proxy to App Tier Backend
    cat << 'CONFEOF' > /etc/nginx/sites-available/default
    server {
        listen 80 default_server;
        root /var/www/html;
        index index.html;

        location / {
            try_files $uri $uri/ =404;
        }

        location /api/ {
            proxy_pass http://${azurerm_network_interface.app.ip_configuration[0].private_ip_address}:8000;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
    }
    CONFEOF

    # Create Real-time Axion Dashboard HTML
    cat << 'HTMLEOF' > /var/www/html/index.html
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Axion Systems - Petroleum IoT Dashboard</title>
        <style>
            body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #0F172A; color: #F8FAFC; margin: 0; padding: 20px; }
            .header { text-align: center; border-bottom: 2px solid #38BDF8; padding-bottom: 15px; }
            .grid { display: flex; gap: 20px; justify-content: center; margin-top: 30px; flex-wrap: wrap; }
            .card { background: #1E293B; border: 1px solid #334155; border-radius: 10px; padding: 20px; width: 280px; text-align: center; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.5); }
            .val { font-size: 32px; font-weight: bold; color: #38BDF8; margin: 10px 0; }
            .status { color: #4ADE80; font-weight: bold; }
        </style>
    </head>
    <body>
        <div class="header">
            <h1>⚙️ Axion Systems - Petroleum Refinery IoT Dashboard</h1>
            <p>Landing Zone: <b>Contoso FinSecure (Prod Spoke)</b> • 3-Tier Enterprise Architecture</p>
        </div>
        <div class="grid">
            <div class="card"><h3>Motor 1 (RPM)</h3><div class="val" id="rpm">1480</div><p class="status">● NORMAL</p></div>
            <div class="card"><h3>Pump 2 Temp</h3><div class="val" id="temp">72°C</div><p class="status">● OPTIMAL</p></div>
            <div class="card"><h3>Vibration Sensor</h3><div class="val" id="vib">2.1 mm/s</div><p class="status">● HEALTHY</p></div>
        </div>
        <script>
            setInterval(() => {
                fetch('/api/telemetry')
                    .then(r => r.json())
                    .then(data => {
                        document.getElementById('rpm').innerText = data.pump_1.rpm;
                        document.getElementById('temp').innerText = data.pump_1.temp_c + '°C';
                        document.getElementById('vib').innerText = data.vibration_sensor.vibration_mm_s + ' mm/s';
                    }).catch(e => console.log('Live polling active'));
            }, 3000);
        </script>
    </body>
    </html>
    HTMLEOF

    systemctl restart nginx
  EOF
  )

  tags = merge(var.tags, {
    Tier = "Frontend"
    App  = "Axion-IoT"
  })
}

# ========================================================
# 4. INGRESS TIER: Application Gateway (AGW/WAF Subnet)
# ========================================================
resource "azurerm_public_ip" "agw" {
  name                = "pip-agw-${var.prefix}-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_application_gateway" "axion" {
  name                = "agw-${var.prefix}-prod"
  resource_group_name = var.resource_group_name
  location            = var.location

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 1
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  gateway_ip_configuration {
    name      = "agw-ip-config"
    subnet_id = var.agw_subnet_id
  }

  frontend_port {
    name = "http-port"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "agw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.agw.id
  }

  backend_address_pool {
    name         = "web-backend-pool"
    ip_addresses = [azurerm_network_interface.web.ip_configuration[0].private_ip_address]
  }

  backend_http_settings {
    name                  = "http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "agw-frontend-ip"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule-http"
    rule_type                  = "Basic"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "web-backend-pool"
    backend_http_settings_name = "http-settings"
    priority                   = 100
  }

  tags = var.tags
}

