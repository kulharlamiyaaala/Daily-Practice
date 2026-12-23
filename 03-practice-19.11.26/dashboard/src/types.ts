export interface KpiSummary {
  timestamp: string;
  clinker_produced_today_mt: number;
  cement_ground_today_mt: number;
  bags_dispatched_today: number;
  plant_oee_percentage: number;
  specific_energy_kwh_per_t: number;
  kiln_burning_zone_temp_c: number;
  kiln_speed_rpm: number;
  trucks_inbound_today: number;
  trucks_outbound_today: number;
  net_inbound_materials_mt: number;
  net_outbound_cement_mt: number;
  active_critical_alarms: number;
  active_warning_alarms: number;
  total_active_alarms: number;
}

export interface TrendHistoryItem {
  timestamp: string;
  temperature: number;
  power_kw: number;
  feed_rate_tph: number;
  vibration: number;
  shell_temp_c: number;
  kiln_rpm: number;
}

export interface SubsystemDetail {
  equipment_id: string;
  temperature: number | null;
  pressure: number | null;
  power_kw: number | null;
  feed_rate_tph: number | null;
  vibration: number | null;
  timestamp: string;
  metrics: Record<string, any>;
}

export interface KilnStatus {
  equipment_id: string;
  status: string;
  burning_zone_temp_c: number;
  shell_temp_c: number;
  kiln_rpm: number;
  drive_power_kw: number;
  feed_rate_tph: number;
  hood_pressure_mbar: number;
  secondary_air_temp_c: number;
  vibration_mms: number;
  last_updated: string;
  subsystems_snapshot: Record<string, SubsystemDetail>;
  trend_history: TrendHistoryItem[];
}

export interface GateLogisticsItem {
  id: string;
  vehicle_no: string;
  vehicle_type: string;
  material_type: string;
  gate_type: 'ENTRY' | 'EXIT';
  gross_weight_t: number;
  tare_weight_t: number;
  net_weight_t: number;
  rfid_tag?: string;
  driver_name?: string;
  transporter?: string;
  weighbridge_id?: string;
  timestamp: string;
}

export interface DailyProductionItem {
  id: string;
  date: string;
  clinker_produced_mt: number;
  cement_ground_mt: number;
  bags_dispatched: number;
  power_consumed_kwh: number;
  specific_energy_kwh_per_t: number;
  oee_percentage: number;
  limestone_crushed_mt?: number;
  coal_consumed_mt?: number;
  fly_ash_consumed_mt?: number;
}

export interface PlantAlarmItem {
  id: string;
  alarm_code: string;
  equipment_id: string;
  equipment_type: string;
  severity: 'CRITICAL' | 'WARNING' | 'INFO';
  parameter: string;
  current_val: number;
  threshold_val: number;
  message: string;
  status: 'ACTIVE' | 'ACKNOWLEDGED' | 'CLEARED';
  acknowledged_by?: string;
  created_at: string;
}
