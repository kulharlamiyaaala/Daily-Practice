-- =============================================================================
-- Rajesh Cements Microservices Monitoring & Management Platform
-- Script 02: Core Schema DDL
-- Database: rajesh_cements_db
-- =============================================================================

-- Ensure extensions are loaded
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. Table: plant_telemetry
-- High-throughput IoT SCADA timeseries table for continuous machinery condition monitoring.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS plant_telemetry (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    equipment_id VARCHAR(64) NOT NULL,
    equipment_type VARCHAR(32) NOT NULL CHECK (
        equipment_type IN (
            'ROTARY_KILN',
            'RAW_MILL',
            'CRUSHER_CONVEYOR',
            'PREHEATER_CYCLONE',
            'CLINKER_COOLER',
            'CEMENT_BALL_MILL',
            'SILO_STORAGE',
            'ESP_BAGHOUSE'
        )
    ),
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    temperature NUMERIC(8, 2),        -- Primary temp (°C) e.g., burning zone, bearing, gas temp
    pressure NUMERIC(8, 2),           -- Static/differential pressure (mbar)
    power_kw NUMERIC(10, 2),          -- Drive motor active power (kW)
    feed_rate_tph NUMERIC(10, 2),     -- Material throughput / feed rate (T/h)
    vibration NUMERIC(8, 2),          -- Peak RMS vibration (mm/s)
    metrics_jsonb JSONB DEFAULT '{}'::jsonb -- Additional sensor metrics (e.g. kiln_rpm, o2_pct, co_pct, dust_mg_nm3, silo_pct)
);

-- Indices for rapid timeseries querying and range aggregation
CREATE INDEX IF NOT EXISTS idx_telemetry_equip_time 
    ON plant_telemetry (equipment_id, timestamp DESC);

CREATE INDEX IF NOT EXISTS idx_telemetry_type_time 
    ON plant_telemetry (equipment_type, timestamp DESC);

CREATE INDEX IF NOT EXISTS idx_telemetry_timestamp 
    ON plant_telemetry (timestamp DESC);

CREATE INDEX IF NOT EXISTS idx_telemetry_metrics_gin 
    ON plant_telemetry USING gin (metrics_jsonb);


-- -----------------------------------------------------------------------------
-- 2. Table: gate_logistics
-- Automated weighbridge, ANPR, and RFID vehicle ingress/egress records.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gate_logistics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vehicle_no VARCHAR(32) NOT NULL,
    vehicle_type VARCHAR(32) NOT NULL CHECK (
        vehicle_type IN (
            'LIMESTONE_DUMPER',
            'COAL_BULKER',
            'FLY_ASH_TANKER',
            'GYPSUM_TRUCK',
            'CEMENT_BAG_TRUCK',
            'BULK_CEMENT_TANKER',
            'SERVICE_VEHICLE'
        )
    ),
    material_type VARCHAR(64) NOT NULL, -- 'LIMESTONE', 'COAL', 'FLY_ASH', 'GYPSUM', 'PPC_BAGS', 'OPC_BAGS', 'BULK_OPC_53'
    gate_type VARCHAR(16) NOT NULL CHECK (gate_type IN ('ENTRY', 'EXIT')),
    gross_weight_t NUMERIC(8, 2) NOT NULL DEFAULT 0.00,
    tare_weight_t NUMERIC(8, 2) NOT NULL DEFAULT 0.00,
    net_weight_t NUMERIC(8, 2) GENERATED ALWAYS AS (
        CASE 
            WHEN gross_weight_t >= tare_weight_t THEN (gross_weight_t - tare_weight_t)
            ELSE 0.00
        END
    ) STORED,
    rfid_tag VARCHAR(64),
    driver_name VARCHAR(128),
    transporter VARCHAR(128),
    weighbridge_id VARCHAR(32) DEFAULT 'WB-01',
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_gate_vehicle_time 
    ON gate_logistics (vehicle_no, timestamp DESC);

CREATE INDEX IF NOT EXISTS idx_gate_timestamp 
    ON gate_logistics (timestamp DESC);

CREATE INDEX IF NOT EXISTS idx_gate_gate_type 
    ON gate_logistics (gate_type, timestamp DESC);


-- -----------------------------------------------------------------------------
-- 3. Table: daily_production
-- Aggregated daily production metrics, OEE, specific energy consumption, and dispatch logs.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS daily_production (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    date DATE NOT NULL UNIQUE,
    clinker_produced_mt NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    cement_ground_mt NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    bags_dispatched INTEGER NOT NULL DEFAULT 0,
    power_consumed_kwh NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    specific_energy_kwh_per_t NUMERIC(8, 2) GENERATED ALWAYS AS (
        CASE 
            WHEN cement_ground_mt > 0 THEN ROUND((power_consumed_kwh / cement_ground_mt)::numeric, 2)
            ELSE 0.00
        END
    ) STORED,
    oee_percentage NUMERIC(5, 2) NOT NULL DEFAULT 0.00 CHECK (oee_percentage >= 0 AND oee_percentage <= 100),
    limestone_crushed_mt NUMERIC(12, 2) DEFAULT 0.00,
    coal_consumed_mt NUMERIC(12, 2) DEFAULT 0.00,
    fly_ash_consumed_mt NUMERIC(12, 2) DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_daily_prod_date 
    ON daily_production (date DESC);


-- -----------------------------------------------------------------------------
-- 4. Table: plant_alarms
-- Industrial SCADA alarm registry with severity tiers, thresholds, and acknowledge workflows.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS plant_alarms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alarm_code VARCHAR(32) NOT NULL,
    equipment_id VARCHAR(64) NOT NULL,
    equipment_type VARCHAR(32) NOT NULL,
    severity VARCHAR(16) NOT NULL CHECK (severity IN ('CRITICAL', 'WARNING', 'INFO')),
    parameter VARCHAR(64) NOT NULL,
    current_val NUMERIC(10, 2) NOT NULL,
    threshold_val NUMERIC(10, 2) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'ACKNOWLEDGED', 'CLEARED')),
    acknowledged_by VARCHAR(64),
    acknowledged_at TIMESTAMPTZ,
    cleared_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_alarms_status_severity 
    ON plant_alarms (status, severity, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_alarms_equipment 
    ON plant_alarms (equipment_id, status);

CREATE INDEX IF NOT EXISTS idx_alarms_created_at 
    ON plant_alarms (created_at DESC);


-- -----------------------------------------------------------------------------
-- 5. Materialized Performance Views for Fast Query Microservice Responses
-- -----------------------------------------------------------------------------

-- View: v_latest_plant_status
-- Returns the single most recent telemetry packet for each equipment component.
CREATE OR REPLACE VIEW v_latest_plant_status AS
SELECT DISTINCT ON (equipment_id)
    id,
    equipment_id,
    equipment_type,
    timestamp,
    temperature,
    pressure,
    power_kw,
    feed_rate_tph,
    vibration,
    metrics_jsonb
FROM plant_telemetry
ORDER BY equipment_id, timestamp DESC;

-- View: v_active_alarms_summary
CREATE OR REPLACE VIEW v_active_alarms_summary AS
SELECT 
    COUNT(*) FILTER (WHERE status = 'ACTIVE' AND severity = 'CRITICAL') AS critical_alarms,
    COUNT(*) FILTER (WHERE status = 'ACTIVE' AND severity = 'WARNING') AS warning_alarms,
    COUNT(*) FILTER (WHERE status = 'ACTIVE') AS total_active_alarms
FROM plant_alarms;

-- View: v_today_logistics_kpi
CREATE OR REPLACE VIEW v_today_logistics_kpi AS
SELECT 
    COUNT(*) FILTER (WHERE gate_type = 'ENTRY' AND timestamp::date = CURRENT_DATE) AS trucks_inbound_today,
    COUNT(*) FILTER (WHERE gate_type = 'EXIT' AND timestamp::date = CURRENT_DATE) AS trucks_outbound_today,
    COALESCE(SUM(net_weight_t) FILTER (WHERE gate_type = 'ENTRY' AND timestamp::date = CURRENT_DATE), 0.00) AS total_inbound_payload_mt,
    COALESCE(SUM(net_weight_t) FILTER (WHERE gate_type = 'EXIT' AND timestamp::date = CURRENT_DATE), 0.00) AS total_outbound_cement_mt
FROM gate_logistics;
