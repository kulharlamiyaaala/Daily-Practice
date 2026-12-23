import React from 'react';
import { DailyProductionItem } from '../types';
import { BarChart3, Package, Layers, Zap } from 'lucide-react';

interface Props {
  data: DailyProductionItem[];
}

export const ProductionSummary: React.FC<Props> = ({ data }) => {
  if (!data || data.length === 0) return null;

  const maxVal = Math.max(...data.map(d => Math.max(d.clinker_produced_mt, d.cement_ground_mt)), 5500);

  return (
    <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-4 flex flex-col shadow-xl">
      {/* Header */}
      <div className="flex items-center justify-between mb-3 border-b border-slate-800/80 pb-2.5">
        <div className="flex items-center gap-2">
          <BarChart3 className="w-4 h-4 text-emerald-400" />
          <span className="text-xs font-bold uppercase tracking-wider text-slate-200">
            7-Day Production &amp; Energy Summary
          </span>
        </div>
        <div className="flex items-center gap-3 text-[10px]">
          <span className="flex items-center gap-1 text-slate-300">
            <span className="w-2.5 h-2.5 rounded-sm bg-amber-500 inline-block"></span> Clinker (MT)
          </span>
          <span className="flex items-center gap-1 text-slate-300">
            <span className="w-2.5 h-2.5 rounded-sm bg-cyan-500 inline-block"></span> Cement Ground (MT)
          </span>
        </div>
      </div>

      {/* Bar Chart Representation */}
      <div className="grid grid-cols-7 gap-2 pt-2 pb-1 items-end h-[160px] border-b border-slate-800/60">
        {data.map(item => {
          const clinkerHeight = (item.clinker_produced_mt / maxVal) * 100;
          const cementHeight = (item.cement_ground_mt / maxVal) * 100;
          const dayName = new Date(item.date).toLocaleDateString([], { weekday: 'short' });

          return (
            <div key={item.id} className="flex flex-col items-center h-full justify-end group">
              {/* Tooltip on hover */}
              <div className="text-[9px] text-slate-400 opacity-0 group-hover:opacity-100 transition-opacity mb-1 font-mono text-center">
                {item.cement_ground_mt} MT
              </div>

              {/* Dual Bars */}
              <div className="flex items-end gap-1 w-full justify-center">
                <div
                  style={{ height: `${clinkerHeight}%` }}
                  className="w-3 bg-amber-500/80 rounded-t-sm group-hover:bg-amber-400 transition-all"
                  title={`Clinker: ${item.clinker_produced_mt} MT`}
                />
                <div
                  style={{ height: `${cementHeight}%` }}
                  className="w-3 bg-cyan-500/80 rounded-t-sm group-hover:bg-cyan-400 transition-all"
                  title={`Cement: ${item.cement_ground_mt} MT`}
                />
              </div>

              {/* Day Label */}
              <div className="text-[10px] text-slate-400 font-mono mt-2">
                {dayName}
              </div>
            </div>
          );
        })}
      </div>

      {/* Production & Energy KPI Grid */}
      <div className="grid grid-cols-3 gap-2 mt-3 pt-1 text-xs">
        <div className="bg-[#090d16] p-2.5 rounded-lg border border-slate-800">
          <div className="text-[10px] text-slate-500 flex items-center gap-1">
            <Layers className="w-3 h-3 text-amber-500" /> 7-Day Clinker
          </div>
          <div className="text-sm font-bold text-slate-100 font-mono mt-0.5">
            {data.reduce((acc, curr) => acc + curr.clinker_produced_mt, 0).toLocaleString()} MT
          </div>
        </div>

        <div className="bg-[#090d16] p-2.5 rounded-lg border border-slate-800">
          <div className="text-[10px] text-slate-500 flex items-center gap-1">
            <Package className="w-3 h-3 text-cyan-400" /> Bags Dispatched
          </div>
          <div className="text-sm font-bold text-cyan-400 font-mono mt-0.5">
            {data.reduce((acc, curr) => acc + curr.bags_dispatched, 0).toLocaleString()}
          </div>
        </div>

        <div className="bg-[#090d16] p-2.5 rounded-lg border border-slate-800">
          <div className="text-[10px] text-slate-500 flex items-center gap-1">
            <Zap className="w-3 h-3 text-yellow-400" /> Avg. Power / MT
          </div>
          <div className="text-sm font-bold text-yellow-400 font-mono mt-0.5">
            {(data.reduce((acc, curr) => acc + curr.specific_energy_kwh_per_t, 0) / data.length).toFixed(1)} kWh/T
          </div>
        </div>
      </div>
    </div>
  );
};
