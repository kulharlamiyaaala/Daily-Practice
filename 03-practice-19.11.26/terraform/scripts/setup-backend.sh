#!/usr/bin/env bash
# =============================================================================
# Rajesh Cements Platform - Automated Zero-Touch Backend Tier Bootstrap
# Target OS: Ubuntu 22.04 / 24.04 LTS
# Role: Dual FastAPI Microservices (Ingestion :8001 & Query :8000)
# =============================================================================
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
DB_HOST="${1:-10.0.1.10}" # Accepts DB private IP as argument or defaults to subnet IP
echo "=== [1/5] Starting Backend Microservices Bootstrap (Target DB: $DB_HOST) ==="

# 1. Update OS and install Python 3 & build dependencies
apt-get update -y
apt-get install -y --no-install-recommends \
    python3-pip \
    python3-venv \
    python3-dev \
    gcc \
    libpq-dev \
    curl \
    git

# 2. Prepare Application Directories
mkdir -p /opt/rajesh-cements/services/ingestion-service
mkdir -p /opt/rajesh-cements/services/query-service

python3 -m venv /opt/rajesh-cements/venv
/opt/rajesh-cements/venv/bin/pip install --upgrade pip
/opt/rajesh-cements/venv/bin/pip install \
    fastapi==0.115.0 \
    uvicorn[standard]==0.30.0 \
    pydantic==2.8.2 \
    pydantic-settings==2.4.0 \
    asyncpg==0.29.0 \
    python-dotenv==1.0.1

# 3. Deploy Environment File
cat << ENV > /opt/rajesh-cements/.env
DB_HOST=${DB_HOST}
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=rajesh_cement_pwd2026
DB_NAME=rajesh_cements_db
ENV

# 4. Create Systemd Service: rajesh-cements-ingestion (:8001)
cat << 'SERVICE' > /etc/systemd/system/rajesh-cements-ingestion.service
[Unit]
Description=Rajesh Cements Ingestion Microservice (:8001)
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/rajesh-cements/services/ingestion-service
EnvironmentFile=/opt/rajesh-cements/.env
ExecStart=/opt/rajesh-cements/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8001 --workers 4
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

# 5. Create Systemd Service: rajesh-cements-query (:8000)
cat << 'SERVICE' > /etc/systemd/system/rajesh-cements-query.service
[Unit]
Description=Rajesh Cements Query Microservice (:8000)
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/rajesh-cements/services/query-service
EnvironmentFile=/opt/rajesh-cements/.env
ExecStart=/opt/rajesh-cements/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
echo "=== Rajesh Cements Backend Microservices Bootstrapped Successfully! ==="
