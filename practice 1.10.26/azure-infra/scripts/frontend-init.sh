#!/bin/bash
# ============================================================
# Frontend VM Initialization Script
# Installs Nginx as a reverse proxy to the backend
# ============================================================
set -euo pipefail

BACKEND_LB_IP="${backend_lb_ip}"

# ── System update ────────────────────────────────────────────
apt-get update -y
apt-get upgrade -y
apt-get install -y nginx curl

# ── Configure Nginx reverse proxy ───────────────────────────
cat > /etc/nginx/sites-available/default << EOF
upstream backend {
    server $BACKEND_LB_IP:8080;
    keepalive 32;
}

server {
    listen 80;
    server_name _;

    # Health check endpoint
    location /health {
        return 200 'OK';
        add_header Content-Type text/plain;
    }

    # Proxy all traffic to backend
    location / {
        proxy_pass         http://backend;
        proxy_http_version 1.1;
        proxy_set_header   Connection "";
        proxy_set_header   Host \$host;
        proxy_set_header   X-Real-IP \$remote_addr;
        proxy_set_header   X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto \$scheme;
        proxy_connect_timeout 5s;
        proxy_read_timeout    60s;
        proxy_send_timeout    60s;
    }
}
EOF

# ── Enable and start Nginx ───────────────────────────────────
systemctl enable nginx
systemctl restart nginx

echo "Frontend VM initialization complete. Backend LB: $BACKEND_LB_IP"

