import React, { useState } from 'react';
import { TrendHistoryItem } from '../types';
import { TrendingUp, Flame, Zap, AlertCircle } from 'lucide-react';

interface Props {
  trends: TrendHistoryItem[];
  currentTemp: number;
  currentPower: number;
}

export const KilnSensorCharts: React.FC<Props> = ({ trends, currentTemp, currentPower }) => {
  const [activeTab, setActiveTab] = useState<'temp' | 'power'>('temp');

  if (!trends || trends.length === 0) {
    return (
      <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-4 text-center text-slate-500 text-xs">
        Loading sensor trend timeseries...
      </div>
    );
  }

  // Calculate SVG scales
  const width = 580;
  const height = 180;
  const padding = { top: 20, right: 30, bottom: 30, left: 50 };
  const graphWidth = width - padding.left - padding.right;
  const graphHeight = height - padding.top - padding.bottom;

  // Temperature ranges
  const minTemp = 1440;
  const maxTemp = 1500;
  const thresholdCrit = 1480;

  // Power ranges
  const minPower = 660;
  const maxPower = 710;

  // Coordinate mappers
  const getX = (idx: number) => padding.left + (idx / Math.max(trends.length - 1, 1)) * graphWidth;
  const getYTemp = (val: number) => padding.top + graphHeight - ((val - minTemp) / (maxTemp - minTemp)) * graphHeight;
  const getYPower = (val: number) => padding.top + graphHeight - ((val - minPower) / (maxPower - minPower)) * graphHeight;

  // Path generators
  const tempPath = trends.map((t, idx) => `${idx === 0 ? 'M' : 'L'} ${getX(idx)} ${getYTemp(t.temperature)}`).join(' ');
  const shellTempPath = trends.map((t, idx) => `${idx === 0 ? 'M' : 'L'} ${getX(idx)} ${getYTemp(t.shell_temp_c * 4.6)}`).join(' '); // Scaled for relative visual correlation
  const powerPath = trends.map((t, idx) => `${idx === 0 ? 'M' : 'L'} ${getX(idx)} ${getYPower(t.power_kw)}`).join(' ');
  const feedPath = trends.map((t, idx) => `${idx === 0 ? 'M' : 'L'} ${getX(idx)} ${getYPower(t.feed_rate_tph * 2.78)}`).join(' ');

  return (
    <div className="bg-[#0f172a] border border-slate-800 rounded-xl p-4 flex flex-col justify-between shadow-xl">
      {/* Chart Header */}
      <div className="flex items-center justify-between mb-3 border-b border-slate-800/80 pb-2.5">
        <div className="flex items-center gap-2">
          <TrendingUp className="w-4 h-4 text-cyan-400" />
          <span className="text-xs font-bold uppercase tracking-wider text-slate-200">
            SCADA Real-Time Telemetry Trends
          </span>
        </div>

        {/* Tab Switcher */}
        <div className="flex items-center gap-1 bg-[#090d16] p-1 rounded-lg border border-slate-800">
          <button
            onClick={() => setActiveTab('temp')}
            className={`text-xs px-2.5 py-1 rounded font-medium transition-colors flex items-center gap-1.5 ${
              activeTab === 'temp'
                ? 'bg-orange-500/20 text-orange-400 border border-orange-500/40'
                : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <Flame className="w-3 h-3" /> Kiln Temperature
          </button>
          <button
            onClick={() => setActiveTab('power')}
            className={`text-xs px-2.5 py-1 rounded font-medium transition-colors flex items-center gap-1.5 ${
              activeTab === 'power'
                ? 'bg-yellow-500/20 text-yellow-400 border border-yellow-500/40'
                : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <Zap className="w-3 h-3" /> Drive Power &amp; Feed
          </button>
        </div>
      </div>

      {/* Metric Callouts */}
      <div className="flex items-center justify-between px-2 mb-2 text-xs">
        {activeTab === 'temp' ? (
          <>
            <div className="flex items-center gap-4">
              <div>
                <span className="text-slate-500 text-[10px]">BURNING ZONE:</span>{' '}
                <span className="text-orange-400 font-bold font-mono text-sm">{currentTemp.toFixed(1)} °C</span>
              </div>
              <div>
                <span className="text-slate-500 text-[10px]">SAFETY THRESHOLD:</span>{' '}
                <span className="text-rose-400 font-bold font-mono">1480.0 °C</span>
              </div>
            </div>
            <div className="flex items-center gap-1 text-[10px] text-amber-400 bg-amber-500/10 px-2 py-0.5 rounded border border-amber-500/20">
              <AlertCircle className="w-3 h-3" /> Target Window: 1450 - 1480°C
            </div>
          </>
        ) : (
          <>
            <div className="flex items-center gap-4">
              <div>
                <span className="text-slate-500 text-[10px]">MAIN DRIVE:</span>{' '}
                <span className="text-yellow-400 font-bold font-mono text-sm">{currentPower.toFixed(0)} kW</span>
              </div>
              <div>
                <span className="text-slate-500 text-[10px]">KILN SPEED:</span>{' '}
                <span className="text-cyan-400 font-bold font-mono">4.20 RPM</span>
              </div>
            </div>
            <div className="text-[10px] text-slate-400">Torque: 94.2% nominal</div>
          </>
        )}
      </div>

      {/* SVG Timeseries Visualizer */}
      <div className="w-full overflow-x-auto">
        <svg viewBox={`0 0 ${width} ${height}`} className="w-full h-auto select-none">
          {/* Grid lines */}
          {[0, 0.25, 0.5, 0.75, 1].map((pct, i) => {
            const y = padding.top + pct * graphHeight;
            const labelVal = activeTab === 'temp' 
              ? Math.round(maxTemp - pct * (maxTemp - minTemp))
              : Math.round(maxPower - pct * (maxPower - minPower));
            return (
              <g key={i}>
                <line
                  x1={padding.left}
                  y1={y}
                  x2={width - padding.right}
                  y2={y}
                  stroke="#1e293b"
                  strokeDasharray="4 4"
                  strokeWidth="1"
                />
                <text x={padding.left - 8} y={y + 3} fill="#64748b" fontSize="9" textAnchor="end" fontFamily="monospace">
                  {labelVal}
                </text>
              </g>
            );
          })}

          {/* Time axis labels */}
          {trends.map((t, idx) => {
            if (idx % 2 === 0 || idx === trends.length - 1) {
              const x = getX(idx);
              return (
                <text key={idx} x={x} y={height - 8} fill="#64748b" fontSize="9" textAnchor="middle" fontFamily="monospace">
                  {t.timestamp}
                </text>
              );
            }
            return null;
          })}

          {/* Critical Threshold Line for Temp */}
          {activeTab === 'temp' && (
            <g>
              <line
                x1={padding.left}
                y1={getYTemp(thresholdCrit)}
                x2={width - padding.right}
                y2={getYTemp(thresholdCrit)}
                stroke="#ef4444"
                strokeWidth="1.5"
                strokeDasharray="6 3"
              />
              <text x={width - padding.right} y={getYTemp(thresholdCrit) - 4} fill="#ef4444" fontSize="9" textAnchor="end" fontWeight="bold">
                CRIT 1480°C
              </text>
            </g>
          )}

          {/* Trend Lines */}
          {activeTab === 'temp' ? (
            <>
              {/* Burning Zone Temp Area Fill */}
              <defs>
                <linearGradient id="tempGlow" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#f97316" stopOpacity="0.4" />
                  <stop offset="100%" stopColor="#ea580c" stopOpacity="0.0" />
                </linearGradient>
              </defs>
              <path
                d={`${tempPath} L ${getX(trends.length - 1)} ${height - padding.bottom} L ${padding.left} ${height - padding.bottom} Z`}
                fill="url(#tempGlow)"
              />
              <path d={tempPath} fill="none" stroke="#f97316" strokeWidth="2.5" strokeLinecap="round" />
              {trends.map((t, idx) => (
                <circle key={idx} cx={getX(idx)} cy={getYTemp(t.temperature)} r="3" fill="#ea580c" stroke="#ffffff" strokeWidth="1" />
              ))}
            </>
          ) : (
            <>
              {/* Power Trend Line */}
              <defs>
                <linearGradient id="powerGlow" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#eab308" stopOpacity="0.35" />
                  <stop offset="100%" stopColor="#ca8a04" stopOpacity="0.0" />
                </linearGradient>
              </defs>
              <path
                d={`${powerPath} L ${getX(trends.length - 1)} ${height - padding.bottom} L ${padding.left} ${height - padding.bottom} Z`}
                fill="url(#powerGlow)"
              />
              <path d={powerPath} fill="none" stroke="#eab308" strokeWidth="2.5" strokeLinecap="round" />
              {trends.map((t, idx) => (
                <circle key={idx} cx={getX(idx)} cy={getYPower(t.power_kw)} r="3" fill="#ca8a04" stroke="#ffffff" strokeWidth="1" />
              ))}
            </>
          )}
        </svg>
      </div>
    </div>
  );
};
