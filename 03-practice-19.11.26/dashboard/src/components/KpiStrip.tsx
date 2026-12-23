import React from 'react';
import { KpiSummary } from '../types';
import { 
  Flame, 
  Activity, 
  Truck, 
  AlertTriangle, 
  Zap, 
  PackageCheck, 
  Layers
} from 'lucide-react';

interface Props {
  kpis: KpiSummary | null;
}

export const KpiStrip: React.FC<Props> = ({ kpis }) => {
  if (!kpis) return null;

  const isKilnHot = kpis.kiln_burning_zone_temp_c >= 1470;
  const hasCriticalAlarms = kpis.active_critical_alarms > 0;

  return (
    <div className="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-7 gap-3 mb-6">
      {/* 1. Clinker Output */}
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 relative overflow-hidden group hover:border-amber-500/50 transition-all">
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Clinker Output</span>
          <Layers className="w-4 h-4 text-amber-500" />
        </div>
        <div className="text-xl font-bold text-slate-100 font-mono">
          {kpis.clinker_produced_today_mt.toLocaleString()} <span className="text-xs text-slate-400 font-sans">MT</span>
        </div>
        <div className="text-[10px] text-emerald-400 mt-1 flex items-center font-medium">
          ↑ +2.4% vs target
        </div>
      </div>

      {/* 2. Cement Output */}
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 relative overflow-hidden group hover:border-cyan-500/50 transition-all">
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Cement Ground</span>
          <PackageCheck className="w-4 h-4 text-cyan-400" />
        </div>
        <div className="text-xl font-bold text-slate-100 font-mono">
          {kpis.cement_ground_today_mt.toLocaleString()} <span className="text-xs text-slate-400 font-sans">MT</span>
        </div>
        <div className="text-[10px] text-slate-400 mt-1">
          {kpis.bags_dispatched_today.toLocaleString()} bags
        </div>
      </div>

      {/* 3. Burning Zone Temp */}
      <div className={`bg-[#0f172a] border rounded-xl p-3.5 relative overflow-hidden group transition-all ${
        isKilnHot ? 'border-orange-500/80 bg-orange-950/20' : 'border-slate-800 hover:border-orange-500/50'
      }`}>
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Kiln Burning Zone</span>
          <Flame className={`w-4 h-4 ${isKilnHot ? 'text-orange-400 animate-pulse' : 'text-orange-500'}`} />
        </div>
        <div className="text-xl font-bold text-orange-400 font-mono">
          {kpis.kiln_burning_zone_temp_c.toFixed(1)} <span className="text-xs text-orange-300 font-sans">°C</span>
        </div>
        <div className="text-[10px] text-slate-400 mt-1 font-mono">
          Speed: {kpis.kiln_speed_rpm.toFixed(2)} RPM
        </div>
      </div>

      {/* 4. Plant OEE */}
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 relative overflow-hidden group hover:border-emerald-500/50 transition-all">
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Plant OEE</span>
          <Activity className="w-4 h-4 text-emerald-400" />
        </div>
        <div className="text-xl font-bold text-emerald-400 font-mono">
          {kpis.plant_oee_percentage.toFixed(1)} <span className="text-xs font-sans">%</span>
        </div>
        <div className="text-[10px] text-slate-400 mt-1">
          World-class standard (&gt;85%)
        </div>
      </div>

      {/* 5. Specific Energy */}
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 relative overflow-hidden group hover:border-yellow-500/50 transition-all">
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Specific Energy</span>
          <Zap className="w-4 h-4 text-yellow-400" />
        </div>
        <div className="text-xl font-bold text-yellow-400 font-mono">
          {kpis.specific_energy_kwh_per_t.toFixed(1)} <span className="text-xs text-slate-400 font-sans">kWh/T</span>
        </div>
        <div className="text-[10px] text-slate-400 mt-1">
          Green plant benchmark
        </div>
      </div>

      {/* 6. Gate Logistics */}
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 relative overflow-hidden group hover:border-blue-500/50 transition-all">
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Weighbridge Traffic</span>
          <Truck className="w-4 h-4 text-blue-400" />
        </div>
        <div className="text-xl font-bold text-blue-400 font-mono flex items-center gap-1.5">
          <span>{kpis.trucks_inbound_today}</span>
          <span className="text-slate-600 text-sm">/</span>
          <span className="text-cyan-400">{kpis.trucks_outbound_today}</span>
        </div>
        <div className="text-[10px] text-slate-400 mt-1">
          {kpis.net_outbound_cement_mt.toFixed(0)} T cement disp.
        </div>
      </div>

      {/* 7. Active Alarms */}
      <div className={`border rounded-xl p-3.5 relative overflow-hidden transition-all ${
        hasCriticalAlarms 
          ? 'bg-rose-950/30 border-rose-500/80 shadow-[0_0_15px_-3px_rgba(244,63,94,0.4)]' 
          : 'bg-[#0f172a] border-slate-800'
      }`}>
        <div className="flex items-center justify-between text-slate-400 text-xs font-medium mb-1">
          <span>Active Alarms</span>
          <AlertTriangle className={`w-4 h-4 ${hasCriticalAlarms ? 'text-rose-400 animate-bounce' : 'text-amber-400'}`} />
        </div>
        <div className={`text-xl font-bold font-mono ${hasCriticalAlarms ? 'text-rose-400' : 'text-amber-400'}`}>
          {kpis.total_active_alarms}
        </div>
        <div className="text-[10px] text-slate-400 mt-1 font-medium">
          {kpis.active_critical_alarms} Crit • {kpis.active_warning_alarms} Warn
        </div>
      </div>
    </div>
  );
};
