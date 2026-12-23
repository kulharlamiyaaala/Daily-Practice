#!/usr/bin/env bash
# =============================================================================
# Rajesh Cements Platform - Automated Zero-Touch Frontend Tier Bootstrap
# Target OS: Ubuntu 22.04 / 24.04 LTS
# Role: Nginx Web Server + React 19 Dashboard (:80)
# =============================================================================
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
BACKEND_HOST="${1:-10.0.1.11}" # Accepts Backend private IP as argument or defaults to subnet IP
echo "=== [1/4] Starting Frontend Dashboard Bootstrap (Target Backend: $BACKEND_HOST) ==="

# 1. Update OS and install Nginx and Node.js
apt-get update -y
apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    gnupg \
    nginx

# Install Node.js 20 LTS for building frontend
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# 2. Configure Nginx Reverse Proxy
cat << NGINX > /etc/nginx/sites-available/rajesh-cements
server {
    listen 80 default_server;
    server_name _;

    root /var/www/rajesh-cements-dashboard;
    index index.html;

    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml image/svg+xml;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    # Proxy to Query Service
    location /api/query/ {
        proxy_pass http://${BACKEND_HOST}:8000/;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    # Proxy to Ingestion Service
    location /api/ingest/ {
        proxy_pass http://${BACKEND_HOST}:8001/;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINX

rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/rajesh-cements /etc/nginx/sites-enabled/

mkdir -p /var/www/rajesh-cements-dashboard

# Check configuration and restart Nginx
nginx -t
systemctl restart nginx
systemctl enable nginx

echo "=== Rajesh Cements Frontend Nginx Server Bootstrapped Successfully! ==="
