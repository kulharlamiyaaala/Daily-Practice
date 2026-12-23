#!/bin/bash
# ============================================================
# Backend VM Initialization Script
# Installs Node.js app server with PostgreSQL connectivity
# ============================================================
set -euo pipefail

DB_HOST="${db_host}"
DB_NAME="${db_name}"
DB_USER="${db_user}"
DB_PASSWORD="${db_password}"
APP_PORT=8080

# ── System update ────────────────────────────────────────────
apt-get update -y
apt-get upgrade -y
apt-get install -y curl wget gnupg2 postgresql-client

# ── Install Node.js 20 LTS ───────────────────────────────────
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# ── Create app directory ─────────────────────────────────────
mkdir -p /opt/app
cd /opt/app

# ── Write environment config ─────────────────────────────────
cat > /opt/app/.env << EOF
NODE_ENV=production
PORT=$APP_PORT
DB_HOST=$DB_HOST
DB_PORT=5432
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_SSL=true
EOF

# ── Minimal package.json placeholder ─────────────────────────
cat > /opt/app/package.json << 'EOF'
{
  "name": "backend-app",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": { "start": "node server.js" }
}
EOF

# ── Minimal health-check server ──────────────────────────────
cat > /opt/app/server.js << 'JSEOF'
const http = require('http');
const server = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('OK');
  } else {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'running', timestamp: new Date() }));
  }
});
server.listen(process.env.PORT || 8080, () => {
  console.log(`Backend listening on port ${process.env.PORT || 8080}`);
});
JSEOF

# ── Systemd service ──────────────────────────────────────────
cat > /etc/systemd/system/backend-app.service << EOF
[Unit]
Description=Backend Application
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/app
EnvironmentFile=/opt/app/.env
ExecStart=/usr/bin/node /opt/app/server.js
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

chown -R www-data:www-data /opt/app
systemctl daemon-reload
systemctl enable backend-app
systemctl start backend-app

echo "Backend VM initialization complete. DB: $DB_HOST/$DB_NAME"

