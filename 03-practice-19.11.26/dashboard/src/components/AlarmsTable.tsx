import React, { useState } from 'react';
import { PlantAlarmItem } from '../types';
import { acknowledgeAlarm, clearAlarm } from '../api';
import { ShieldAlert, AlertCircle, CheckCircle2, XCircle, BellRing } from 'lucide-react';

interface Props {
  alarms: PlantAlarmItem[];
  onAlarmsChanged: () => void;
}

export const AlarmsTable: React.FC<Props> = ({ alarms, onAlarmsChanged }) => {
  const [processingId, setProcessingId] = useState<string | null>(null);

  const handleAcknowledge = async (id: string) => {
    setProcessingId(id);
    await acknowledgeAlarm(id, "Shift Engineer");
    setProcessingId(null);
    onAlarmsChanged();
  };

  const handleClear = async (id: string) => {
    setProcessingId(id);
    await clearAlarm(id);
    setProcessingId(null);
    onAlarmsChanged();
  };

  return (
    <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-4 flex flex-col shadow-xl">
      {/* Table Header */}
      <div className="flex items-center justify-between mb-3 border-b border-slate-800/80 pb-2.5">
        <div className="flex items-center gap-2">
          <BellRing className="w-4 h-4 text-rose-500 animate-pulse" />
          <span className="text-xs font-bold uppercase tracking-wider text-slate-200">
            Active Machinery &amp; Emission Alarms
          </span>
          <span className="bg-rose-500/10 text-rose-400 text-[10px] px-2 py-0.5 rounded-full font-mono border border-rose-500/20">
            {alarms.length} Unresolved
          </span>
        </div>
        <div className="text-[10px] text-slate-400">
          Auto-trip safety monitoring active
        </div>
      </div>

      {/* Alarms Content */}
      <div className="overflow-x-auto">
        {alarms.length === 0 ? (
          <div className="text-center py-6 text-slate-500 text-xs flex items-center justify-center gap-2">
            <CheckCircle2 className="w-4 h-4 text-emerald-400" /> All machinery operating within nominal safety thresholds.
          </div>
        ) : (
          <table className="w-full text-left text-xs">
            <thead>
              <tr className="border-b border-slate-800 text-slate-400 font-mono text-[10px]">
                <th className="pb-2 font-medium">SEVERITY</th>
                <th className="pb-2 font-medium">CODE / UNIT</th>
                <th className="pb-2 font-medium">PARAMETER</th>
                <th className="pb-2 font-medium">MEASURED / LIMIT</th>
                <th className="pb-2 font-medium">MESSAGE</th>
                <th className="pb-2 font-medium text-right">ACTION</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/50">
              {alarms.map(alarm => {
                const isCrit = alarm.severity === 'CRITICAL';
                const isWarn = alarm.severity === 'WARNING';
                const isAck = alarm.status === 'ACKNOWLEDGED';

                return (
                  <tr key={alarm.id} className="hover:bg-slate-800/20 transition-colors">
                    {/* Severity Badge */}
                    <td className="py-2.5 pr-2">
                      <span className={`inline-flex items-center gap-1 text-[10px] font-bold px-2 py-0.5 rounded-md ${
                        isCrit 
                          ? 'bg-rose-950/70 text-rose-400 border border-rose-700/60' 
                          : isWarn
                          ? 'bg-amber-950/70 text-amber-400 border border-amber-700/60'
                          : 'bg-blue-950/70 text-blue-400 border border-blue-700/60'
                      }`}>
                        {isCrit ? <ShieldAlert className="w-3 h-3" /> : <AlertCircle className="w-3 h-3" />}
                        {alarm.severity}
                      </span>
                    </td>

                    {/* Unit / Code */}
                    <td className="py-2.5 pr-2">
                      <div className="font-mono font-bold text-slate-200">{alarm.alarm_code}</div>
                      <div className="text-[10px] text-slate-400 font-mono">{alarm.equipment_id}</div>
                    </td>

                    {/* Parameter */}
                    <td className="py-2.5 pr-2 text-slate-300 font-mono text-[11px]">
                      {alarm.parameter}
                    </td>

                    {/* Measured vs Limit */}
                    <td className="py-2.5 pr-2 font-mono">
                      <span className={isCrit ? 'text-rose-400 font-bold' : 'text-amber-400 font-bold'}>
                        {alarm.current_val.toFixed(2)}
                      </span>
                      <span className="text-slate-500"> / {alarm.threshold_val.toFixed(2)}</span>
                    </td>

                    {/* Message */}
                    <td className="py-2.5 pr-2 text-slate-300 text-[11px] max-w-xs truncate" title={alarm.message}>
                      {alarm.message}
                      {alarm.acknowledged_by && (
                        <div className="text-[9px] text-slate-500 italic">Ack: {alarm.acknowledged_by}</div>
                      )}
                    </td>

                    {/* Action buttons */}
                    <td className="py-2.5 text-right space-x-1.5 whitespace-nowrap">
                      {!isAck ? (
                        <button
                          disabled={processingId === alarm.id}
                          onClick={() => handleAcknowledge(alarm.id)}
                          className="text-[10px] bg-slate-800 hover:bg-slate-700 text-amber-400 border border-amber-500/30 px-2 py-1 rounded font-medium transition-colors"
                        >
                          Ack
                        </button>
                      ) : (
                        <button
                          disabled={processingId === alarm.id}
                          onClick={() => handleClear(alarm.id)}
                          className="text-[10px] bg-emerald-950 hover:bg-emerald-900 text-emerald-400 border border-emerald-500/40 px-2 py-1 rounded font-medium transition-colors"
                        >
                          Clear
                        </button>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        )}
      </div>
    </div>
  );
};
