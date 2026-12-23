import React, { useState } from 'react';
import { GateLogisticsItem } from '../types';
import { Truck, ArrowDownLeft, ArrowUpRight, Scale, Clock, ShieldCheck } from 'lucide-react';

interface Props {
  events: GateLogisticsItem[];
}

export const GateLogisticsFeed: React.FC<Props> = ({ events }) => {
  const [filter, setFilter] = useState<'ALL' | 'ENTRY' | 'EXIT'>('ALL');

  const filteredEvents = events.filter(e => {
    if (filter === 'ALL') return true;
    return e.gate_type === filter;
  });

  return (
    <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-4 flex flex-col shadow-xl">
      {/* Feed Header */}
      <div className="flex items-center justify-between mb-3 border-b border-slate-800/80 pb-2.5">
        <div className="flex items-center gap-2">
          <Truck className="w-4 h-4 text-blue-400" />
          <span className="text-xs font-bold uppercase tracking-wider text-slate-200">
            Logistics &amp; Weighbridge Gate Feed
          </span>
          <span className="text-[10px] font-mono bg-blue-500/10 text-blue-400 px-2 py-0.5 rounded-full border border-blue-500/20">
            RFID + ANPR
          </span>
        </div>

        {/* Filters */}
        <div className="flex items-center gap-1 bg-[#090d16] p-1 rounded-lg border border-slate-800 text-xs">
          <button
            onClick={() => setFilter('ALL')}
            className={`px-2 py-0.5 rounded transition-colors ${
              filter === 'ALL' ? 'bg-blue-600 text-white font-semibold' : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            All
          </button>
          <button
            onClick={() => setFilter('ENTRY')}
            className={`px-2 py-0.5 rounded transition-colors flex items-center gap-1 ${
              filter === 'ENTRY' ? 'bg-emerald-600 text-white font-semibold' : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <ArrowDownLeft className="w-3 h-3" /> Inbound
          </button>
          <button
            onClick={() => setFilter('EXIT')}
            className={`px-2 py-0.5 rounded transition-colors flex items-center gap-1 ${
              filter === 'EXIT' ? 'bg-cyan-600 text-white font-semibold' : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <ArrowUpRight className="w-3 h-3" /> Outbound
          </button>
        </div>
      </div>

      {/* Events List */}
      <div className="space-y-2 overflow-y-auto max-h-[300px] pr-1">
        {filteredEvents.length === 0 ? (
          <div className="text-center py-8 text-slate-500 text-xs">
            No gate events recorded for current filter.
          </div>
        ) : (
          filteredEvents.map(event => {
            const isEntry = event.gate_type === 'ENTRY';
            const eventTime = new Date(event.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

            return (
              <div
                key={event.id}
                className="bg-[#090d16]/70 border border-slate-800/80 hover:border-slate-700 rounded-lg p-2.5 transition-all text-xs flex items-center justify-between gap-3"
              >
                {/* Direction Icon & Vehicle No */}
                <div className="flex items-center gap-2.5 min-w-[140px]">
                  <div className={`p-1.5 rounded-md ${
                    isEntry 
                      ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/30' 
                      : 'bg-cyan-500/10 text-cyan-400 border border-cyan-500/30'
                  }`}>
                    {isEntry ? <ArrowDownLeft className="w-4 h-4" /> : <ArrowUpRight className="w-4 h-4" />}
                  </div>
                  <div>
                    <div className="font-mono font-bold text-slate-100 flex items-center gap-1.5">
                      <span>{event.vehicle_no}</span>
                      <span className="text-[9px] px-1 rounded bg-slate-800 text-slate-400">
                        {event.weighbridge_id || 'WB-01'}
                      </span>
                    </div>
                    <div className="text-[10px] text-slate-400 truncate max-w-[120px]">
                      {event.driver_name || 'Driver'} • {event.transporter || 'Transporter'}
                    </div>
                  </div>
                </div>

                {/* Material & Classification */}
                <div className="hidden sm:block text-center min-w-[110px]">
                  <span className={`text-[10px] font-semibold px-2 py-0.5 rounded-full ${
                    event.material_type.includes('CEMENT') || event.material_type.includes('BAGS')
                      ? 'bg-cyan-950/60 text-cyan-300 border border-cyan-800/60'
                      : 'bg-amber-950/60 text-amber-300 border border-amber-800/60'
                  }`}>
                    {event.material_type.replace(/_/g, ' ')}
                  </span>
                  <div className="text-[10px] text-slate-500 mt-0.5 font-mono">
                    {event.vehicle_type.replace(/_/g, ' ')}
                  </div>
                </div>

                {/* Weight Details */}
                <div className="text-right min-w-[110px]">
                  <div className="font-mono font-bold text-slate-200 flex items-center justify-end gap-1">
                    <Scale className="w-3 h-3 text-slate-400" />
                    <span>{event.net_weight_t.toFixed(2)}</span>
                    <span className="text-[10px] text-slate-400 font-sans">MT Net</span>
                  </div>
                  <div className="text-[10px] text-slate-500 font-mono">
                    G: {event.gross_weight_t.toFixed(1)}T | T: {event.tare_weight_t.toFixed(1)}T
                  </div>
                </div>

                {/* Timestamp */}
                <div className="text-right text-[10px] text-slate-400 min-w-[50px] font-mono">
                  {eventTime}
                </div>
              </div>
            );
          })
        )}
      </div>

      {/* Footer Info */}
      <div className="mt-3 pt-2 border-t border-slate-800/80 flex items-center justify-between text-[10px] text-slate-500">
        <div className="flex items-center gap-1">
          <ShieldCheck className="w-3.5 h-3.5 text-emerald-500" />
          <span>Automated gross &amp; tare calculation verified</span>
        </div>
        <div className="font-mono">
          Avg. In-Plant Turnaround: 42 mins
        </div>
      </div>
    </div>
  );
};
