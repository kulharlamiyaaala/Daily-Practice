import React, { useEffect, useState } from 'react';
import { 
  KpiSummary, 
  KilnStatus, 
  GateLogisticsItem, 
  DailyProductionItem, 
  PlantAlarmItem 
} from './types';
import { 
  fetchDashboardKpis, 
  fetchKilnStatus, 
  fetchGateLogistics, 
  fetchDailyProduction, 
  fetchActiveAlarms 
} from './api';
import { KpiStrip } from './components/KpiStrip';
import { DigitalTwin3D } from './components/DigitalTwin3D';
import { KilnSensorCharts } from './components/KilnSensorCharts';
import { GateLogisticsFeed } from './components/GateLogisticsFeed';
import { AlarmsTable } from './components/AlarmsTable';
import { ProductionSummary } from './components/ProductionSummary';
import { 
  Factory, 
  RefreshCw, 
  Wifi, 
  ShieldCheck, 
  Clock,
  Layers,
  Building2
} from 'lucide-react';

export const App: React.FC = () => {
  const [kpis, setKpis] = useState<KpiSummary | null>(null);
  const [kilnStatus, setKilnStatus] = useState<KilnStatus | null>(null);
  const [gateEvents, setGateEvents] = useState<GateLogisticsItem[]>([]);
  const [productionData, setProductionData] = useState<DailyProductionItem[]>([]);
  const [alarms, setAlarms] = useState<PlantAlarmItem[]>([]);
  const [lastRefreshed, setLastRefreshed] = useState<Date>(new Date());
  const [isRefreshing, setIsRefreshing] = useState<boolean>(false);

  const loadAllData = async () => {
    setIsRefreshing(true);
    try {
      const [k, ks, g, p, a] = await Promise.all([
        fetchDashboardKpis(),
        fetchKilnStatus(),
        fetchGateLogistics(),
        fetchDailyProduction(),
        fetchActiveAlarms()
      ]);
      setKpis(k);
      setKilnStatus(ks);
      setGateEvents(g);
      setProductionData(p);
      setAlarms(a);
      setLastRefreshed(new Date());
    } finally {
      setIsRefreshing(false);
    }
  };

  useEffect(() => {
    loadAllData();
    // 5-second automatic polling cycle for SCADA telemetry
    const interval = setInterval(loadAllData, 5000);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="min-h-screen bg-[#090d16] text-slate-100 flex flex-col">
      {/* Top Navigation Bar */}
      <header className="border-b border-slate-800 bg-[#0f172a]/90 backdrop-blur sticky top-0 z-30 px-4 py-2.5">
        <div className="max-w-[1720px] mx-auto flex items-center justify-between">
          {/* Brand Logo & Plant Identification */}
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-amber-500 to-orange-600 flex items-center justify-center shadow-lg shadow-amber-500/20">
              <Factory className="w-6 h-6 text-slate-950" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <span className="font-extrabold text-base tracking-wide text-slate-100">
                  RAJESH CEMENTS
                </span>
                <span className="bg-amber-500/10 text-amber-400 text-[10px] font-bold px-2 py-0.5 rounded border border-amber-500/30">
                  PLANT LINE-1
                </span>
              </div>
              <div className="text-[11px] text-slate-400 flex items-center gap-2">
                <span>Integrated Cement Complex • Nimbahera Plant</span>
                <span className="text-slate-600">•</span>
                <span className="flex items-center gap-1 text-emerald-400">
                  <Wifi className="w-3 h-3" /> SCADA DCS Online
                </span>
              </div>
            </div>
          </div>

          {/* Right Status Actions */}
          <div className="flex items-center gap-4 text-xs">
            <div className="hidden sm:flex items-center gap-2 text-slate-400 bg-slate-900/80 px-3 py-1.5 rounded-lg border border-slate-800 font-mono text-[11px]">
              <Clock className="w-3.5 h-3.5 text-slate-500" />
              <span>SYNC: {lastRefreshed.toLocaleTimeString()}</span>
            </div>

            <button
              onClick={loadAllData}
              disabled={isRefreshing}
              className="flex items-center gap-1.5 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold px-3 py-1.5 rounded-lg transition-colors text-xs shadow-md shadow-amber-500/10 disabled:opacity-50"
            >
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              <span className="hidden sm:inline">Refresh</span>
            </button>
          </div>
        </div>
      </header>

      {/* Main Dashboard Workspace */}
      <main className="flex-1 max-w-[1720px] w-full mx-auto p-4 space-y-4">
        {/* Tier 1 KPI Metric Strip */}
        <KpiStrip kpis={kpis} />

        {/* Section 1: 3D Digital Twin & Sensor Timeseries Charts */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-4">
          {/* 3D Digital Twin (7 Cols) */}
          <div className="lg:col-span-7">
            <DigitalTwin3D kilnStatus={kilnStatus} />
          </div>

          {/* Sensor Trends (5 Cols) */}
          <div className="lg:col-span-5 flex flex-col justify-between">
            <KilnSensorCharts 
              trends={kilnStatus?.trend_history || []} 
              currentTemp={kilnStatus?.burning_zone_temp_c || 1465.8}
              currentPower={kilnStatus?.drive_power_kw || 690.4}
            />
            {/* Quick Plant Health Note */}
            <div className="mt-4 bg-[#0f172a] border border-slate-800 rounded-xl p-3.5 text-xs text-slate-400 flex items-center justify-between">
              <div className="flex items-center gap-2">
                <ShieldCheck className="w-4 h-4 text-emerald-400" />
                <span>Refractory Brick Lining Integrity: <strong className="text-slate-200">Optimal (315°C Shell)</strong></span>
              </div>
              <span className="font-mono text-cyan-400 text-[11px]">Next Revamp: 180 Days</span>
            </div>
          </div>
        </div>

        {/* Section 2: Gate Logistics, 7-Day Production, and Industrial Alarms */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {/* Inbound/Outbound Weighbridge Logistics */}
          <GateLogisticsFeed events={gateEvents} />

          {/* 7-Day Production & Specific Energy */}
          <ProductionSummary data={productionData} />

          {/* Active SCADA Alarms */}
          <AlarmsTable alarms={alarms} onAlarmsChanged={loadAllData} />
        </div>
      </main>

      {/* Footer */}
      <footer className="border-t border-slate-800/80 bg-[#090d16] px-4 py-3 text-[11px] text-slate-500">
        <div className="max-w-[1720px] mx-auto flex flex-col sm:flex-row items-center justify-between gap-2">
          <div>
            © 2026 Rajesh Cements Enterprise Ltd. • Integrated SCADA DCS &amp; Logistics Monitoring Platform
          </div>
          <div className="flex items-center gap-3 font-mono text-[10px]">
            <span>FastAPI Ingestion :8001</span>
            <span>•</span>
            <span>FastAPI Query :8000</span>
            <span>•</span>
            <span>PostgreSQL 16 :5432</span>
          </div>
        </div>
      </footer>
    </div>
  );
};
