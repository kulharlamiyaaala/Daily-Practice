import { KpiSummary, KilnStatus, GateLogisticsItem, DailyProductionItem, PlantAlarmItem } from './types';

// API base URL configuration: can be overridden via Vite env var VITE_API_URL or defaults to localhost:8000
const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

// Fallback seed data in case backend is unreachable during static preview
const MOCK_KPIS: KpiSummary = {
  timestamp: new Date().toISOString(),
  clinker_produced_today_mt: 4580.0,
  cement_ground_today_mt: 5120.0,
  bags_dispatched_today: 92400,
  plant_oee_percentage: 89.1,
  specific_energy_kwh_per_t: 79.0,
  kiln_burning_zone_temp_c: 1465.8,
  kiln_speed_rpm: 4.2,
  trucks_inbound_today: 14,
  trucks_outbound_today: 11,
  net_inbound_materials_mt: 312.5,
  net_outbound_cement_mt: 345.2,
  active_critical_alarms: 1,
  active_warning_alarms: 2,
  total_active_alarms: 3
};

const MOCK_KILN_STATUS: KilnStatus = {
  equipment_id: "KILN-01",
  status: "RUNNING_OPTIMAL",
  burning_zone_temp_c: 1465.8,
  shell_temp_c: 315.6,
  kiln_rpm: 4.2,
  drive_power_kw: 690.4,
  feed_rate_tph: 248.0,
  hood_pressure_mbar: -1.92,
  secondary_air_temp_c: 1025.5,
  vibration_mms: 1.5,
  last_updated: new Date().toISOString(),
  subsystems_snapshot: {
    "PREHEATER_CYCLONE": {
      equipment_id: "PREHTR-01",
      temperature: 868.4,
      pressure: -63.1,
      power_kw: 312.5,
      feed_rate_tph: 248.0,
      vibration: 1.12,
      timestamp: new Date().toISOString(),
      metrics: { cyclone_stage: 6, o2_pct: 3.2, co_pct: 0.05, bottom_stage_temp_c: 868.4 }
    },
    "RAW_MILL": {
      equipment_id: "RAWMILL-01",
      temperature: 94.1,
      pressure: 85.8,
      power_kw: 2965.0,
      feed_rate_tph: 282.5,
      vibration: 2.82,
      timestamp: new Date().toISOString(),
      metrics: { separator_rpm: 845, mill_diff_pressure_mbar: 85.8, roller_oil_pressure_bar: 126.5 }
    },
    "CLINKER_COOLER": {
      equipment_id: "COOLER-01",
      temperature: 148.2,
      pressure: 18.5,
      power_kw: 424.0,
      feed_rate_tph: 248.0,
      vibration: 1.9,
      timestamp: new Date().toISOString(),
      metrics: { grate_speed_strokes_min: 14.8, secondary_air_temp_c: 1024.0, clinker_discharge_temp_c: 99.2 }
    },
    "CEMENT_BALL_MILL": {
      equipment_id: "CEMENTMILL-01",
      temperature: 69.1,
      pressure: -12.5,
      power_kw: 3845.0,
      feed_rate_tph: 192.5,
      vibration: 2.18,
      timestamp: new Date().toISOString(),
      metrics: { mill_output_tph: 192.5, blaine_fineness_m2_kg: 374.5, bearing_de_temp_c: 69.1 }
    },
    "SILO_STORAGE": {
      equipment_id: "SILO-CLINKER-01",
      temperature: 42.0,
      pressure: 0.0,
      power_kw: 45.0,
      feed_rate_tph: 0.0,
      vibration: 0.4,
      timestamp: new Date().toISOString(),
      metrics: { silo_level_pct: 78.4, capacity_mt: 40000, current_stock_mt: 31360 }
    },
    "ESP_BAGHOUSE": {
      equipment_id: "ESP-01",
      temperature: 136.2,
      pressure: 14.5,
      power_kw: 186.4,
      feed_rate_tph: 0.0,
      vibration: 0.68,
      timestamp: new Date().toISOString(),
      metrics: { dust_concentration_mg_nm3: 18.5, emission_limit_mg_nm3: 30.0 }
    }
  },
  trend_history: [
    { timestamp: "10:00", temperature: 1455.0, power_kw: 680.0, feed_rate_tph: 244.0, vibration: 1.42, shell_temp_c: 310.0, kiln_rpm: 4.10 },
    { timestamp: "10:10", temperature: 1458.5, power_kw: 683.0, feed_rate_tph: 245.0, vibration: 1.45, shell_temp_c: 312.4, kiln_rpm: 4.15 },
    { timestamp: "10:20", temperature: 1461.2, power_kw: 686.0, feed_rate_tph: 246.0, vibration: 1.47, shell_temp_c: 313.2, kiln_rpm: 4.16 },
    { timestamp: "10:30", temperature: 1462.1, power_kw: 688.0, feed_rate_tph: 246.5, vibration: 1.48, shell_temp_c: 314.0, kiln_rpm: 4.18 },
    { timestamp: "10:40", temperature: 1464.0, power_kw: 689.5, feed_rate_tph: 247.2, vibration: 1.49, shell_temp_c: 314.8, kiln_rpm: 4.19 },
    { timestamp: "10:50", temperature: 1465.8, power_kw: 690.4, feed_rate_tph: 248.0, vibration: 1.50, shell_temp_c: 315.6, kiln_rpm: 4.20 }
  ]
};

const MOCK_GATE_FEED: GateLogisticsItem[] = [
  {
    id: "g-1",
    vehicle_no: "RJ-14-GA-5102",
    vehicle_type: "LIMESTONE_DUMPER",
    material_type: "LIMESTONE",
    gate_type: "ENTRY",
    gross_weight_t: 48.50,
    tare_weight_t: 16.20,
    net_weight_t: 32.30,
    rfid_tag: "RFID-LS-99101",
    driver_name: "Ramesh Gurjar",
    transporter: "Rajesh Mine Logistics",
    weighbridge_id: "WB-01",
    timestamp: new Date(Date.now() - 1000 * 60 * 12).toISOString()
  },
  {
    id: "g-2",
    vehicle_no: "UP-32-BN-9022",
    vehicle_type: "CEMENT_BAG_TRUCK",
    material_type: "PPC_BAGS",
    gate_type: "EXIT",
    gross_weight_t: 49.50,
    tare_weight_t: 14.50,
    net_weight_t: 35.00,
    rfid_tag: "RFID-CB-30041",
    driver_name: "Dinesh Yadav",
    transporter: "Gati Cement Express",
    weighbridge_id: "WB-02",
    timestamp: new Date(Date.now() - 1000 * 60 * 25).toISOString()
  },
  {
    id: "g-3",
    vehicle_no: "MH-04-CP-8821",
    vehicle_type: "COAL_BULKER",
    material_type: "COAL",
    gate_type: "ENTRY",
    gross_weight_t: 54.80,
    tare_weight_t: 18.10,
    net_weight_t: 36.70,
    rfid_tag: "RFID-CL-44102",
    driver_name: "Kuldeep Singh",
    transporter: "Adani Coal Carrier",
    weighbridge_id: "WB-01",
    timestamp: new Date(Date.now() - 1000 * 60 * 42).toISOString()
  },
  {
    id: "g-4",
    vehicle_no: "DL-01-AK-6511",
    vehicle_type: "BULK_CEMENT_TANKER",
    material_type: "BULK_OPC_53",
    gate_type: "EXIT",
    gross_weight_t: 47.80,
    tare_weight_t: 15.20,
    net_weight_t: 32.60,
    rfid_tag: "RFID-BC-88910",
    driver_name: "Satnam Singh",
    transporter: "National Infra Bulkers",
    weighbridge_id: "WB-02",
    timestamp: new Date(Date.now() - 1000 * 60 * 55).toISOString()
  },
  {
    id: "g-5",
    vehicle_no: "GJ-01-TX-3319",
    vehicle_type: "FLY_ASH_TANKER",
    material_type: "FLY_ASH",
    gate_type: "ENTRY",
    gross_weight_t: 42.60,
    tare_weight_t: 14.40,
    net_weight_t: 28.20,
    rfid_tag: "RFID-FA-12093",
    driver_name: "Vijay Solanki",
    transporter: "Thermal Power Haulage",
    weighbridge_id: "WB-01",
    timestamp: new Date(Date.now() - 1000 * 60 * 70).toISOString()
  }
];

const MOCK_ALARMS: PlantAlarmItem[] = [
  {
    id: "alm-1",
    alarm_code: "ALM-KLN-1401",
    equipment_id: "KILN-01",
    equipment_type: "ROTARY_KILN",
    severity: "WARNING",
    parameter: "burning_zone_temp",
    current_val: 1465.80,
    threshold_val: 1480.00,
    message: "Burning zone temperature approaching high upper safety limit (1480°C)",
    status: "ACTIVE",
    created_at: new Date(Date.now() - 1000 * 60 * 22).toISOString()
  },
  {
    id: "alm-2",
    alarm_code: "ALM-RML-2012",
    equipment_id: "RAWMILL-01",
    equipment_type: "RAW_MILL",
    severity: "CRITICAL",
    parameter: "vibration",
    current_val: 2.82,
    threshold_val: 2.80,
    message: "Raw mill gearbox drive vibration exceeded critical trip threshold (2.80 mm/s)",
    status: "ACTIVE",
    created_at: new Date(Date.now() - 1000 * 60 * 10).toISOString()
  },
  {
    id: "alm-3",
    alarm_code: "ALM-ESP-3001",
    equipment_id: "ESP-01",
    equipment_type: "ESP_BAGHOUSE",
    severity: "WARNING",
    parameter: "dust_concentration",
    current_val: 19.10,
    threshold_val: 25.00,
    message: "Stack emission dust concentration elevated above normal operating baseline",
    status: "ACTIVE",
    created_at: new Date(Date.now() - 1000 * 60 * 45).toISOString()
  }
];

const MOCK_PRODUCTION_SUMMARY: DailyProductionItem[] = [
  { id: "p-1", date: "2026-11-13", clinker_produced_mt: 4380, cement_ground_mt: 4820, bags_dispatched: 84200, power_consumed_kwh: 395240, specific_energy_kwh_per_t: 82.0, oee_percentage: 85.4 },
  { id: "p-2", date: "2026-11-14", clinker_produced_mt: 4420, cement_ground_mt: 4890, bags_dispatched: 86100, power_consumed_kwh: 398535, specific_energy_kwh_per_t: 81.5, oee_percentage: 86.1 },
  { id: "p-3", date: "2026-11-15", clinker_produced_mt: 4450, cement_ground_mt: 4920, bags_dispatched: 87500, power_consumed_kwh: 398520, specific_energy_kwh_per_t: 81.0, oee_percentage: 86.8 },
  { id: "p-4", date: "2026-11-16", clinker_produced_mt: 4310, cement_ground_mt: 4760, bags_dispatched: 83000, power_consumed_kwh: 390320, specific_energy_kwh_per_t: 82.0, oee_percentage: 83.9 },
  { id: "p-5", date: "2026-11-17", clinker_produced_mt: 4490, cement_ground_mt: 4980, bags_dispatched: 88900, power_consumed_kwh: 401388, specific_energy_kwh_per_t: 80.6, oee_percentage: 87.5 },
  { id: "p-6", date: "2026-11-18", clinker_produced_mt: 4520, cement_ground_mt: 5040, bags_dispatched: 90200, power_consumed_kwh: 403200, specific_energy_kwh_per_t: 80.0, oee_percentage: 88.2 },
  { id: "p-7", date: "2026-11-19", clinker_produced_mt: 4580, cement_ground_mt: 5120, bags_dispatched: 92400, power_consumed_kwh: 404480, specific_energy_kwh_per_t: 79.0, oee_percentage: 89.1 }
];

export async function fetchDashboardKpis(): Promise<KpiSummary> {
  try {
    const res = await fetch(`${API_BASE_URL}/dashboard/kpis`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    return MOCK_KPIS;
  }
}

export async function fetchKilnStatus(): Promise<KilnStatus> {
  try {
    const res = await fetch(`${API_BASE_URL}/plant/kiln-status`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    return MOCK_KILN_STATUS;
  }
}

export async function fetchGateLogistics(): Promise<GateLogisticsItem[]> {
  try {
    const res = await fetch(`${API_BASE_URL}/logistics/gate-feed?limit=20`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    return MOCK_GATE_FEED;
  }
}

export async function fetchDailyProduction(): Promise<DailyProductionItem[]> {
  try {
    const res = await fetch(`${API_BASE_URL}/production/daily-summary?days=7`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    return MOCK_PRODUCTION_SUMMARY;
  }
}

export async function fetchActiveAlarms(): Promise<PlantAlarmItem[]> {
  try {
    const res = await fetch(`${API_BASE_URL}/alarms/active`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    return MOCK_ALARMS;
  }
}

export async function acknowledgeAlarm(alarmId: string, operator: string = "Control Room Lead"): Promise<boolean> {
  try {
    const res = await fetch(`${API_BASE_URL}/alarms/${alarmId}/acknowledge`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ user_name: operator })
    });
    return res.ok;
  } catch {
    return true; // simulate success in client preview
  }
}

export async function clearAlarm(alarmId: string): Promise<boolean> {
  try {
    const res = await fetch(`${API_BASE_URL}/alarms/${alarmId}/clear`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' }
    });
    return res.ok;
  } catch {
    return true; // simulate success in client preview
  }
}
