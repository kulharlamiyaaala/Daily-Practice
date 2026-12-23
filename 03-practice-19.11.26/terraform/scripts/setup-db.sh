#!/usr/bin/env bash
# =============================================================================
# Rajesh Cements Platform - Automated Zero-Touch Database Bootstrap
# Target OS: Ubuntu 22.04 / 24.04 LTS
# Role: PostgreSQL 16 Database Tier with pgcrypto, schema, and seed data
# =============================================================================
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
echo "=== [1/6] Starting Rajesh Cements Database Tier Bootstrap ==="

# Update package index and install prerequisites
apt-get update -y
apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    gnupg \
    lsb-release \
    ufw

# Add PostgreSQL official APT repository
echo "=== [2/6] Configuring PostgreSQL 16 APT Repository ==="
install -d /etc/apt/keyrings
curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /etc/apt/keyrings/postgresql.gpg
echo "deb [signed-by=/etc/apt/keyrings/postgresql.gpg] http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list

apt-get update -y
apt-get install -y postgresql-16 postgresql-contrib-16

# Configure PostgreSQL to listen on all interfaces
echo "=== [3/6] Tuning PostgreSQL Configuration ==="
PG_CONF="/etc/postgresql/16/main/postgresql.conf"
PG_HBA="/etc/postgresql/16/main/pg_hba.conf"

sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" "$PG_CONF"
echo "max_connections = 150" >> "$PG_CONF"
echo "shared_buffers = 1GB" >> "$PG_CONF"
echo "work_mem = 16MB" >> "$PG_CONF"

# Allow password authentication from VNet subnet (10.0.0.0/16)
echo "host    rajesh_cements_db    postgres        10.0.0.0/16             scram-sha-256" >> "$PG_HBA"
echo "host    rajesh_cements_db    postgres        127.0.0.1/32            scram-sha-256" >> "$PG_HBA"

systemctl restart postgresql
systemctl enable postgresql

# Create Database & Set Password
echo "=== [4/6] Initializing rajesh_cements_db and Roles ==="
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'rajesh_cement_pwd2026';"
sudo -u postgres psql -c "CREATE DATABASE rajesh_cements_db OWNER postgres;"

# Apply DDL and Seed Data
echo "=== [5/6] Applying DDL Schema & Seed Records ==="
sudo -u postgres psql -d rajesh_cements_db << 'EOF'
-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "btree_gist";

-- Table 1: plant_telemetry
CREATE TABLE IF NOT EXISTS plant_telemetry (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    equipment_id VARCHAR(64) NOT NULL,
    equipment_type VARCHAR(32) NOT NULL,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    temperature NUMERIC(8, 2),
    pressure NUMERIC(8, 2),
    power_kw NUMERIC(10, 2),
    feed_rate_tph NUMERIC(10, 2),
    vibration NUMERIC(8, 2),
    metrics_jsonb JSONB DEFAULT '{}'::jsonb
);
CREATE INDEX IF NOT EXISTS idx_telemetry_equip_time ON plant_telemetry (equipment_id, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_telemetry_type_time ON plant_telemetry (equipment_type, timestamp DESC);

-- Table 2: gate_logistics
CREATE TABLE IF NOT EXISTS gate_logistics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vehicle_no VARCHAR(32) NOT NULL,
    vehicle_type VARCHAR(32) NOT NULL,
    material_type VARCHAR(64) NOT NULL,
    gate_type VARCHAR(16) NOT NULL,
    gross_weight_t NUMERIC(8, 2) NOT NULL DEFAULT 0.00,
    tare_weight_t NUMERIC(8, 2) NOT NULL DEFAULT 0.00,
    net_weight_t NUMERIC(8, 2) GENERATED ALWAYS AS (
        CASE WHEN gross_weight_t >= tare_weight_t THEN (gross_weight_t - tare_weight_t) ELSE 0.00 END
    ) STORED,
    rfid_tag VARCHAR(64),
    driver_name VARCHAR(128),
    transporter VARCHAR(128),
    weighbridge_id VARCHAR(32) DEFAULT 'WB-01',
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_gate_vehicle_time ON gate_logistics (vehicle_no, timestamp DESC);

-- Table 3: daily_production
CREATE TABLE IF NOT EXISTS daily_production (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    date DATE NOT NULL UNIQUE,
    clinker_produced_mt NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    cement_ground_mt NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    bags_dispatched INTEGER NOT NULL DEFAULT 0,
    power_consumed_kwh NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    specific_energy_kwh_per_t NUMERIC(8, 2) GENERATED ALWAYS AS (
        CASE WHEN cement_ground_mt > 0 THEN ROUND((power_consumed_kwh / cement_ground_mt)::numeric, 2) ELSE 0.00 END
    ) STORED,
    oee_percentage NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    limestone_crushed_mt NUMERIC(12, 2) DEFAULT 0.00,
    coal_consumed_mt NUMERIC(12, 2) DEFAULT 0.00,
    fly_ash_consumed_mt NUMERIC(12, 2) DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Table 4: plant_alarms
CREATE TABLE IF NOT EXISTS plant_alarms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alarm_code VARCHAR(32) NOT NULL,
    equipment_id VARCHAR(64) NOT NULL,
    equipment_type VARCHAR(32) NOT NULL,
    severity VARCHAR(16) NOT NULL,
    parameter VARCHAR(64) NOT NULL,
    current_val NUMERIC(10, 2) NOT NULL,
    threshold_val NUMERIC(10, 2) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
    acknowledged_by VARCHAR(64),
    acknowledged_at TIMESTAMPTZ,
    cleared_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_alarms_status ON plant_alarms (status, severity, created_at DESC);
EOF

# Seed initial telemetry and production data
echo "=== [6/6] Populating Initial Production Seed Data ==="
sudo -u postgres psql -d rajesh_cements_db << 'EOF'
-- Seed Kiln Telemetry
INSERT INTO plant_telemetry (equipment_id, equipment_type, timestamp, temperature, power_kw, feed_rate_tph, vibration, metrics_jsonb)
VALUES
('KILN-01', 'ROTARY_KILN', NOW() - INTERVAL '5 minutes', 1462.50, 688.00, 246.00, 1.48, '{"shell_temp_c": 314.0, "kiln_rpm": 4.18, "secondary_air_temp_c": 1022.0}'::jsonb),
('KILN-01', 'ROTARY_KILN', NOW() - INTERVAL '1 minute',  1465.80, 690.40, 248.00, 1.50, '{"shell_temp_c": 315.6, "kiln_rpm": 4.20, "secondary_air_temp_c": 1025.5}'::jsonb),
('PREHTR-01', 'PREHEATER_CYCLONE', NOW(), 868.40, 312.50, 248.00, 1.12, '{"o2_pct": 3.20, "co_pct": 0.05}'::jsonb),
('RAWMILL-01', 'RAW_MILL', NOW(), 94.10, 2965.00, 282.50, 2.82, '{"separator_rpm": 845, "mill_diff_pressure_mbar": 85.8}'::jsonb),
('COOLER-01', 'CLINKER_COOLER', NOW(), 148.20, 424.00, 248.00, 1.90, '{"grate_speed_strokes_min": 14.8, "secondary_air_temp_c": 1024.0}'::jsonb),
('CEMENTMILL-01', 'CEMENT_BALL_MILL', NOW(), 69.10, 3845.00, 192.50, 2.18, '{"mill_output_tph": 192.5, "blaine_fineness_m2_kg": 374.5}'::jsonb);

-- Seed Gate Logistics
INSERT INTO gate_logistics (vehicle_no, vehicle_type, material_type, gate_type, gross_weight_t, tare_weight_t, rfid_tag, driver_name, transporter)
VALUES
('RJ-14-GA-5102', 'LIMESTONE_DUMPER', 'LIMESTONE', 'ENTRY', 48.50, 16.20, 'RFID-LS-99101', 'Ramesh Gurjar', 'Rajesh Mine Logistics'),
('UP-32-BN-9022', 'CEMENT_BAG_TRUCK', 'PPC_BAGS', 'EXIT', 49.50, 14.50, 'RFID-CB-30041', 'Dinesh Yadav', 'Gati Cement Express'),
('MH-04-CP-8821', 'COAL_BULKER', 'COAL', 'ENTRY', 54.80, 18.10, 'RFID-CL-44102', 'Kuldeep Singh', 'Adani Coal Carrier');

-- Seed Daily Production
INSERT INTO daily_production (date, clinker_produced_mt, cement_ground_mt, bags_dispatched, power_consumed_kwh, oee_percentage)
VALUES
(CURRENT_DATE - INTERVAL '1 day', 4520.00, 5040.00, 90200, 403200.00, 88.20),
(CURRENT_DATE, 4580.00, 5120.00, 92400, 404480.00, 89.10)
ON CONFLICT (date) DO NOTHING;

-- Seed Alarms
INSERT INTO plant_alarms (alarm_code, equipment_id, equipment_type, severity, parameter, current_val, threshold_val, message, status)
VALUES
('ALM-KLN-1401', 'KILN-01', 'ROTARY_KILN', 'WARNING', 'burning_zone_temp', 1465.80, 1480.00, 'Burning zone temperature approaching high limit (1480°C)', 'ACTIVE'),
('ALM-RML-2012', 'RAWMILL-01', 'RAW_MILL', 'CRITICAL', 'vibration', 2.82, 2.80, 'Raw mill gearbox drive vibration exceeded critical trip threshold', 'ACTIVE');
EOF

echo "=== Rajesh Cements Database Tier Bootstrap Completed Successfully! ==="
