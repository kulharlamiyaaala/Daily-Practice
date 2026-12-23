-- =============================================================================
-- Rajesh Cements Microservices Monitoring & Management Platform
-- Script 03: Production Seed Data
-- Database: rajesh_cements_db
-- =============================================================================

-- Clear existing sample data if re-running
TRUNCATE TABLE plant_telemetry, gate_logistics, daily_production, plant_alarms CASCADE;

-- -----------------------------------------------------------------------------
-- 1. Seed SCADA Machinery Telemetry
-- -----------------------------------------------------------------------------

-- Rotary Kiln Line 1 (Core Clinker Burning Island)
INSERT INTO plant_telemetry (equipment_id, equipment_type, timestamp, temperature, pressure, power_kw, feed_rate_tph, vibration, metrics_jsonb)
VALUES
('KILN-01', 'ROTARY_KILN', NOW() - INTERVAL '5 minutes', 1458.50, -1.85, 685.20, 245.00, 1.45, '{"shell_temp_c": 312.4, "kiln_rpm": 4.15, "burning_zone_temp_c": 1458.5, "secondary_air_temp_c": 1018.0, "hood_pressure_mbar": -1.85, "drive_current_a": 420.5}'::jsonb),
('KILN-01', 'ROTARY_KILN', NOW() - INTERVAL '3 minutes', 1462.10, -1.90, 688.00, 246.50, 1.48, '{"shell_temp_c": 314.0, "kiln_rpm": 4.18, "burning_zone_temp_c": 1462.1, "secondary_air_temp_c": 1022.0, "hood_pressure_mbar": -1.90, "drive_current_a": 422.0}'::jsonb),
('KILN-01', 'ROTARY_KILN', NOW() - INTERVAL '1 minute',  1465.80, -1.92, 690.40, 248.00, 1.50, '{"shell_temp_c": 315.6, "kiln_rpm": 4.20, "burning_zone_temp_c": 1465.8, "secondary_air_temp_c": 1025.5, "hood_pressure_mbar": -1.92, "drive_current_a": 424.8}'::jsonb),

-- Preheater 6-Stage Cyclone Tower
('PREHTR-01', 'PREHEATER_CYCLONE', NOW() - INTERVAL '4 minutes', 865.00, -62.40, 310.00, 246.00, 1.10, '{"cyclone_stage": 6, "gas_outlet_temp_c": 318.0, "bottom_stage_temp_c": 865.0, "o2_pct": 3.15, "co_pct": 0.04, "draft_fan_speed_rpm": 980}'::jsonb),
('PREHTR-01', 'PREHEATER_CYCLONE', NOW() - INTERVAL '1 minute',  868.40, -63.10, 312.50, 248.00, 1.12, '{"cyclone_stage": 6, "gas_outlet_temp_c": 320.5, "bottom_stage_temp_c": 868.4, "o2_pct": 3.20, "co_pct": 0.05, "draft_fan_speed_rpm": 985}'::jsonb),

-- Raw Material Vertical Roller Mill (VRM)
('RAWMILL-01', 'RAW_MILL', NOW() - INTERVAL '6 minutes', 92.40, 84.50, 2940.00, 280.00, 2.75, '{"roller_oil_pressure_bar": 125.0, "separator_rpm": 840, "mill_diff_pressure_mbar": 84.5, "drive_gearbox_vibration_mms": 2.75, "product_moisture_pct": 0.82}'::jsonb),
('RAWMILL-01', 'RAW_MILL', NOW() - INTERVAL '2 minutes', 94.10, 85.80, 2965.00, 282.50, 2.82, '{"roller_oil_pressure_bar": 126.5, "separator_rpm": 845, "mill_diff_pressure_mbar": 85.8, "drive_gearbox_vibration_mms": 2.82, "product_moisture_pct": 0.80}'::jsonb),

-- Raw Material Crusher & Feed Conveyors
('CRUSHER-01', 'CRUSHER_CONVEYOR', NOW() - INTERVAL '5 minutes', 58.20, 0.00, 540.00, 450.00, 3.42, '{"motor_current_a": 142.5, "conveyor_belt_speed_ms": 2.4, "bearing_de_temp_c": 58.2, "bearing_nde_temp_c": 54.8, "vibration_rms_mms": 3.42}'::jsonb),
('CRUSHER-01', 'CRUSHER_CONVEYOR', NOW() - INTERVAL '1 minute',  59.00, 0.00, 545.00, 455.00, 3.48, '{"motor_current_a": 144.0, "conveyor_belt_speed_ms": 2.4, "bearing_de_temp_c": 59.0, "bearing_nde_temp_c": 55.2, "vibration_rms_mms": 3.48}'::jsonb),

-- Clinker Cooler (Reciprocating Grate Cooler)
('COOLER-01', 'CLINKER_COOLER', NOW() - INTERVAL '5 minutes', 145.00, 18.20, 420.00, 245.00, 1.85, '{"grate_speed_strokes_min": 14.5, "cooling_fan_pressure_mbar": 48.0, "clinker_discharge_temp_c": 98.5, "secondary_air_temp_c": 1020.0, "tertiary_air_temp_c": 875.0}'::jsonb),
('COOLER-01', 'CLINKER_COOLER', NOW() - INTERVAL '1 minute',  148.20, 18.50, 424.00, 248.00, 1.90, '{"grate_speed_strokes_min": 14.8, "cooling_fan_pressure_mbar": 48.5, "clinker_discharge_temp_c": 99.2, "secondary_air_temp_c": 1024.0, "tertiary_air_temp_c": 878.0}'::jsonb),

-- Cement Grinding Ball Mill Line 1
('CEMENTMILL-01', 'CEMENT_BALL_MILL', NOW() - INTERVAL '5 minutes', 68.50, -12.40, 3820.00, 190.00, 2.15, '{"mill_output_tph": 190.0, "bearing_de_temp_c": 68.5, "bearing_nde_temp_c": 65.2, "separator_power_kw": 320.0, "blaine_fineness_m2_kg": 372.0}'::jsonb),
('CEMENTMILL-01', 'CEMENT_BALL_MILL', NOW() - INTERVAL '1 minute',  69.10, -12.50, 3845.00, 192.50, 2.18, '{"mill_output_tph": 192.5, "bearing_de_temp_c": 69.1, "bearing_nde_temp_c": 65.8, "separator_power_kw": 322.5, "blaine_fineness_m2_kg": 374.5}'::jsonb),

-- Silos & Storage Levels
('SILO-CLINKER-01', 'SILO_STORAGE', NOW() - INTERVAL '1 minute', 42.00, 0.00, 45.00, 0.00, 0.40, '{"silo_level_pct": 78.4, "capacity_mt": 40000, "current_stock_mt": 31360, "silo_type": "CLINKER"}'::jsonb),
('SILO-FLYASH-01',  'SILO_STORAGE', NOW() - INTERVAL '1 minute', 38.00, 0.00, 30.00, 0.00, 0.35, '{"silo_level_pct": 82.5, "capacity_mt": 15000, "current_stock_mt": 12375, "silo_type": "FLY_ASH"}'::jsonb),
('SILO-CEMENT-01',  'SILO_STORAGE', NOW() - INTERVAL '1 minute', 45.00, 0.00, 55.00, 0.00, 0.45, '{"silo_level_pct": 71.2, "capacity_mt": 30000, "current_stock_mt": 21360, "silo_type": "CEMENT_OPC_53"}'::jsonb),

-- ESP & Baghouse Emission Filters
('ESP-01', 'ESP_BAGHOUSE', NOW() - INTERVAL '5 minutes', 135.00, 14.20, 185.00, 0.00, 0.65, '{"dust_concentration_mg_nm3": 18.5, "emission_limit_mg_nm3": 30.0, "spark_rate_per_min": 12, "high_voltage_kv": 55.2}'::jsonb),
('ESP-01', 'ESP_BAGHOUSE', NOW() - INTERVAL '1 minute',  136.20, 14.50, 186.40, 0.00, 0.68, '{"dust_concentration_mg_nm3": 19.1, "emission_limit_mg_nm3": 30.0, "spark_rate_per_min": 14, "high_voltage_kv": 55.0}'::jsonb);


-- -----------------------------------------------------------------------------
-- 2. Seed Gate Logistics & Automated Weighbridge Records
-- -----------------------------------------------------------------------------
INSERT INTO gate_logistics (vehicle_no, vehicle_type, material_type, gate_type, gross_weight_t, tare_weight_t, rfid_tag, driver_name, transporter, weighbridge_id, timestamp)
VALUES
-- Inbound raw materials
('RJ-14-GA-5102', 'LIMESTONE_DUMPER',  'LIMESTONE',     'ENTRY', 48.50, 16.20, 'RFID-LS-99101', 'Ramesh Gurjar',    'Rajesh Mine Logistics', 'WB-01', NOW() - INTERVAL '4 hours'),
('RJ-14-GA-5102', 'LIMESTONE_DUMPER',  'LIMESTONE',     'EXIT',  16.20, 16.20, 'RFID-LS-99101', 'Ramesh Gurjar',    'Rajesh Mine Logistics', 'WB-02', NOW() - INTERVAL '2 hours 45 minutes'),
('MH-04-CP-8821', 'COAL_BULKER',       'COAL',          'ENTRY', 54.80, 18.10, 'RFID-CL-44102', 'Kuldeep Singh',    'Adani Coal Carrier',    'WB-01', NOW() - INTERVAL '3 hours 30 minutes'),
('MH-04-CP-8821', 'COAL_BULKER',       'COAL',          'EXIT',  18.10, 18.10, 'RFID-CL-44102', 'Kuldeep Singh',    'Adani Coal Carrier',    'WB-02', NOW() - INTERVAL '2 hours 10 minutes'),
('GJ-01-TX-3319', 'FLY_ASH_TANKER',    'FLY_ASH',       'ENTRY', 42.60, 14.40, 'RFID-FA-12093', 'Vijay Solanki',    'Thermal Power Haulage', 'WB-01', NOW() - INTERVAL '2 hours 15 minutes'),
('GJ-01-TX-3319', 'FLY_ASH_TANKER',    'FLY_ASH',       'EXIT',  14.40, 14.40, 'RFID-FA-12093', 'Vijay Solanki',    'Thermal Power Haulage', 'WB-02', NOW() - INTERVAL '1 hour 20 minutes'),
('RJ-19-UB-7740', 'GYPSUM_TRUCK',      'GYPSUM',        'ENTRY', 38.90, 12.80, 'RFID-GY-77312', 'Mahendra Beniwal', 'Marwar Transports',     'WB-01', NOW() - INTERVAL '1 hour 45 minutes'),

-- Outbound finished cement dispatches
('UP-32-BN-9022', 'CEMENT_BAG_TRUCK',   'PPC_BAGS',      'ENTRY', 14.50, 14.50, 'RFID-CB-30041', 'Dinesh Yadav',     'Gati Cement Express',   'WB-01', NOW() - INTERVAL '3 hours'),
('UP-32-BN-9022', 'CEMENT_BAG_TRUCK',   'PPC_BAGS',      'EXIT',  49.50, 14.50, 'RFID-CB-30041', 'Dinesh Yadav',     'Gati Cement Express',   'WB-02', NOW() - INTERVAL '1 hour 15 minutes'),
('DL-01-AK-6511', 'BULK_CEMENT_TANKER', 'BULK_OPC_53',   'ENTRY', 15.20, 15.20, 'RFID-BC-88910', 'Satnam Singh',     'National Infra Bulkers','WB-01', NOW() - INTERVAL '2 hours'),
('DL-01-AK-6511', 'BULK_CEMENT_TANKER', 'BULK_OPC_53',   'EXIT',  47.80, 15.20, 'RFID-BC-88910', 'Satnam Singh',     'National Infra Bulkers','WB-02', NOW() - INTERVAL '40 minutes'),
('MP-09-HQ-1234', 'CEMENT_BAG_TRUCK',   'OPC_BAGS',      'ENTRY', 14.80, 14.80, 'RFID-CB-99411', 'Jagdish Chouhan',  'Central Freight',       'WB-01', NOW() - INTERVAL '30 minutes');


-- -----------------------------------------------------------------------------
-- 3. Seed Daily Production & KPI History (Past 7 Days)
-- -----------------------------------------------------------------------------
INSERT INTO daily_production (date, clinker_produced_mt, cement_ground_mt, bags_dispatched, power_consumed_kwh, oee_percentage, limestone_crushed_mt, coal_consumed_mt, fly_ash_consumed_mt)
VALUES
(CURRENT_DATE - INTERVAL '6 days', 4380.00, 4820.00, 84200, 395240.00, 85.40, 6800.00, 520.00, 1205.00),
(CURRENT_DATE - INTERVAL '5 days', 4420.00, 4890.00, 86100, 398535.00, 86.10, 6850.00, 526.00, 1222.00),
(CURRENT_DATE - INTERVAL '4 days', 4450.00, 4920.00, 87500, 398520.00, 86.80, 6900.00, 530.00, 1230.00),
(CURRENT_DATE - INTERVAL '3 days', 4310.00, 4760.00, 83000, 390320.00, 83.90, 6680.00, 514.00, 1190.00),
(CURRENT_DATE - INTERVAL '2 days', 4490.00, 4980.00, 88900, 401388.00, 87.50, 6960.00, 535.00, 1245.00),
(CURRENT_DATE - INTERVAL '1 day',  4520.00, 5040.00, 90200, 403200.00, 88.20, 7010.00, 538.00, 1260.00),
(CURRENT_DATE,                     4580.00, 5120.00, 92400, 404480.00, 89.10, 7100.00, 542.00, 1280.00);


-- -----------------------------------------------------------------------------
-- 4. Seed Plant Alarms
-- -----------------------------------------------------------------------------
INSERT INTO plant_alarms (alarm_code, equipment_id, equipment_type, severity, parameter, current_val, threshold_val, message, status, created_at)
VALUES
('ALM-KLN-1401', 'KILN-01',     'ROTARY_KILN',       'WARNING',  'burning_zone_temp', 1465.80, 1480.00, 'Burning zone temperature approaching high upper safety limit (1480°C)', 'ACTIVE', NOW() - INTERVAL '22 minutes'),
('ALM-ESP-3001', 'ESP-01',      'ESP_BAGHOUSE',      'WARNING',  'dust_concentration',  19.10,   25.00, 'Stack emission dust concentration elevated above normal operating baseline', 'ACTIVE', NOW() - INTERVAL '45 minutes'),
('ALM-RML-2012', 'RAWMILL-01',  'RAW_MILL',          'CRITICAL', 'vibration',            2.82,    2.80, 'Raw mill gearbox drive vibration exceeded critical trip threshold (2.80 mm/s)', 'ACTIVE', NOW() - INTERVAL '10 minutes'),
('ALM-PHT-1029', 'PREHTR-01',   'PREHEATER_CYCLONE', 'INFO',     'o2_pct',               3.20,    3.50, 'Preheater bottom cyclone stage oxygen ratio normalized after feed adjustment', 'ACKNOWLEDGED', NOW() - INTERVAL '3 hours'),
('ALM-CLR-4008', 'COOLER-01',   'CLINKER_COOLER',    'INFO',     'clinker_discharge_temp', 99.20, 110.00, 'Clinker cooler grate speed automatic ramp-up completed successfully', 'CLEARED', NOW() - INTERVAL '6 hours');

-- Update acknowledged sample
UPDATE plant_alarms 
SET acknowledged_by = 'Suresh Nair (Control Room Engineer)', acknowledged_at = NOW() - INTERVAL '2 hours 30 minutes'
WHERE alarm_code = 'ALM-PHT-1029';

UPDATE plant_alarms 
SET cleared_at = NOW() - INTERVAL '5 hours 15 minutes'
WHERE alarm_code = 'ALM-CLR-4008';
