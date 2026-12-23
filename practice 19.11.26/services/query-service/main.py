import json
import logging
from contextlib import asynccontextmanager
from datetime import datetime, date
from typing import List, Optional, Dict, Any

from fastapi import FastAPI, HTTPException, status, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from config import settings
from database import init_db_pool, close_db_pool, get_db_pool

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] [%(name)s]: %(message)s"
)
logger = logging.getLogger("rajesh-cements.query")


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info(f"Starting {settings.SERVICE_NAME} on port {settings.PORT}...")
    try:
        await init_db_pool()
    except Exception as e:
        logger.error(f"Failed to connect to PostgreSQL database on startup: {e}")
    yield
    logger.info(f"Shutting down {settings.SERVICE_NAME}...")
    await close_db_pool()


app = FastAPI(
    title="Rajesh Cements - SCADA & Logistics Query Microservice",
    description="High-speed read-path API serving real-time KPIs, Digital Twin telemetry, gate weighbridge feeds, and plant alarms to the dashboard.",
    version="1.0.0",
    lifespan=lifespan
)

# Enable CORS for React Dashboard
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# -----------------------------------------------------------------------------
# Response Schemas
# -----------------------------------------------------------------------------
class KpiSummaryResponse(BaseModel):
    timestamp: datetime
    clinker_produced_today_mt: float
    cement_ground_today_mt: float
    bags_dispatched_today: int
    plant_oee_percentage: float
    specific_energy_kwh_per_t: float
    kiln_burning_zone_temp_c: float
    kiln_speed_rpm: float
    trucks_inbound_today: int
    trucks_outbound_today: int
    net_inbound_materials_mt: float
    net_outbound_cement_mt: float
    active_critical_alarms: int
    active_warning_alarms: int
    total_active_alarms: int


class TelemetryItem(BaseModel):
    id: str
    equipment_id: str
    equipment_type: str
    timestamp: datetime
    temperature: Optional[float] = None
    pressure: Optional[float] = None
    power_kw: Optional[float] = None
    feed_rate_tph: Optional[float] = None
    vibration: Optional[float] = None
    metrics_jsonb: Dict[str, Any] = {}


class KilnStatusResponse(BaseModel):
    equipment_id: str
    status: str
    burning_zone_temp_c: float
    shell_temp_c: float
    kiln_rpm: float
    drive_power_kw: float
    feed_rate_tph: float
    hood_pressure_mbar: float
    secondary_air_temp_c: float
    vibration_mms: float
    last_updated: datetime
    subsystems_snapshot: Dict[str, Any]
    trend_history: List[Dict[str, Any]]


class GateLogisticsItem(BaseModel):
    id: str
    vehicle_no: str
    vehicle_type: str
    material_type: str
    gate_type: str
    gross_weight_t: float
    tare_weight_t: float
    net_weight_t: float
    rfid_tag: Optional[str] = None
    driver_name: Optional[str] = None
    transporter: Optional[str] = None
    weighbridge_id: Optional[str] = None
    timestamp: datetime


class DailyProductionItem(BaseModel):
    id: str
    date: date
    clinker_produced_mt: float
    cement_ground_mt: float
    bags_dispatched: int
    power_consumed_kwh: float
    specific_energy_kwh_per_t: float
    oee_percentage: float
    limestone_crushed_mt: Optional[float] = None
    coal_consumed_mt: Optional[float] = None
    fly_ash_consumed_mt: Optional[float] = None


class PlantAlarmItem(BaseModel):
    id: str
    alarm_code: str
    equipment_id: str
    equipment_type: str
    severity: str
    parameter: str
    current_val: float
    threshold_val: float
    message: str
    status: str
    acknowledged_by: Optional[str] = None
    created_at: datetime


class AlarmActionRequest(BaseModel):
    user_name: Optional[str] = Field("Control Room Engineer", description="Operator name")


# -----------------------------------------------------------------------------
# Endpoints
# -----------------------------------------------------------------------------

@app.get("/health")
async def health_check():
    """Health check endpoint for container probes."""
    db_ok = False
    try:
        pool = get_db_pool()
        async with pool.acquire() as conn:
            val = await conn.fetchval("SELECT 1;")
            db_ok = (val == 1)
    except Exception as e:
        logger.error(f"Health check DB probe failed: {e}")

    return {
        "status": "healthy" if db_ok else "degraded",
        "service": settings.SERVICE_NAME,
        "database_connected": db_ok,
        "timestamp": datetime.utcnow()
    }


@app.get("/dashboard/kpis", response_model=KpiSummaryResponse)
async def get_dashboard_kpis():
    """
    Returns consolidated high-level KPIs for the executive header strip:
    Daily production, OEE, energy consumption, kiln temperature, active alarms, and gate throughput.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        # 1. Fetch latest production row for today (or most recent)
        prod_row = await conn.fetchrow("""
            SELECT clinker_produced_mt, cement_ground_mt, bags_dispatched,
                   oee_percentage, specific_energy_kwh_per_t
            FROM daily_production
            ORDER BY date DESC
            LIMIT 1;
        """)

        # 2. Fetch latest Rotary Kiln condition
        kiln_row = await conn.fetchrow("""
            SELECT temperature, metrics_jsonb
            FROM plant_telemetry
            WHERE equipment_type = 'ROTARY_KILN'
            ORDER BY timestamp DESC
            LIMIT 1;
        """)

        # 3. Fetch today's logistics aggregates
        logistics_row = await conn.fetchrow("""
            SELECT 
                COUNT(*) FILTER (WHERE gate_type = 'ENTRY') AS inbound_trucks,
                COUNT(*) FILTER (WHERE gate_type = 'EXIT') AS outbound_trucks,
                COALESCE(SUM(net_weight_t) FILTER (WHERE gate_type = 'ENTRY'), 0.0) AS inbound_payload,
                COALESCE(SUM(net_weight_t) FILTER (WHERE gate_type = 'EXIT'), 0.0) AS outbound_cement
            FROM gate_logistics
            WHERE timestamp >= CURRENT_DATE;
        """)

        # 4. Fetch active alarm counts
        alarms_row = await conn.fetchrow("""
            SELECT 
                COUNT(*) FILTER (WHERE severity = 'CRITICAL') AS crit_count,
                COUNT(*) FILTER (WHERE severity = 'WARNING') AS warn_count,
                COUNT(*) AS total_count
            FROM plant_alarms
            WHERE status = 'ACTIVE';
        """)

    kiln_metrics = kiln_row["metrics_jsonb"] if kiln_row and kiln_row["metrics_jsonb"] else {}
    if isinstance(kiln_metrics, str):
        kiln_metrics = json.loads(kiln_metrics)

    return KpiSummaryResponse(
        timestamp=datetime.utcnow(),
        clinker_produced_today_mt=float(prod_row["clinker_produced_mt"]) if prod_row else 4580.0,
        cement_ground_today_mt=float(prod_row["cement_ground_mt"]) if prod_row else 5120.0,
        bags_dispatched_today=int(prod_row["bags_dispatched"]) if prod_row else 92400,
        plant_oee_percentage=float(prod_row["oee_percentage"]) if prod_row else 89.1,
        specific_energy_kwh_per_t=float(prod_row["specific_energy_kwh_per_t"]) if prod_row else 79.0,
        kiln_burning_zone_temp_c=float(kiln_row["temperature"]) if kiln_row and kiln_row["temperature"] else 1465.8,
        kiln_speed_rpm=float(kiln_metrics.get("kiln_rpm", 4.2)),
        trucks_inbound_today=int(logistics_row["inbound_trucks"]) if logistics_row else 7,
        trucks_outbound_today=int(logistics_row["outbound_trucks"]) if logistics_row else 5,
        net_inbound_materials_mt=float(logistics_row["inbound_payload"]) if logistics_row else 158.4,
        net_outbound_cement_mt=float(logistics_row["outbound_cement"]) if logistics_row else 142.6,
        active_critical_alarms=int(alarms_row["crit_count"]) if alarms_row else 1,
        active_warning_alarms=int(alarms_row["warn_count"]) if alarms_row else 2,
        total_active_alarms=int(alarms_row["total_count"]) if alarms_row else 3
    )


@app.get("/plant/kiln-status", response_model=KilnStatusResponse)
async def get_kiln_status():
    """
    Returns live condition monitoring data for the Rotary Kiln island,
    timeseries trend points for charts, and snapshot telemetry for connected subsystems.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        # Latest Kiln status
        latest_kiln = await conn.fetchrow("""
            SELECT id, equipment_id, timestamp, temperature, pressure, power_kw, feed_rate_tph, vibration, metrics_jsonb
            FROM plant_telemetry
            WHERE equipment_type = 'ROTARY_KILN'
            ORDER BY timestamp DESC
            LIMIT 1;
        """)

        # Recent trend points for Kiln
        trend_rows = await conn.fetch("""
            SELECT timestamp, temperature, power_kw, feed_rate_tph, vibration, metrics_jsonb
            FROM plant_telemetry
            WHERE equipment_type = 'ROTARY_KILN'
            ORDER BY timestamp DESC
            LIMIT 20;
        """)

        # Subsystems snapshot
        subsystems_rows = await conn.fetch("""
            SELECT DISTINCT ON (equipment_type)
                equipment_id, equipment_type, timestamp, temperature, pressure, power_kw, feed_rate_tph, vibration, metrics_jsonb
            FROM plant_telemetry
            ORDER BY equipment_type, timestamp DESC;
        """)

    metrics = latest_kiln["metrics_jsonb"] if latest_kiln and latest_kiln["metrics_jsonb"] else {}
    if isinstance(metrics, str):
        metrics = json.loads(metrics)

    # Subsystems dictionary
    subsystems_dict = {}
    for r in subsystems_rows:
        sub_metrics = r["metrics_jsonb"] or {}
        if isinstance(sub_metrics, str):
            sub_metrics = json.loads(sub_metrics)
        subsystems_dict[r["equipment_type"]] = {
            "equipment_id": r["equipment_id"],
            "temperature": float(r["temperature"]) if r["temperature"] is not None else None,
            "pressure": float(r["pressure"]) if r["pressure"] is not None else None,
            "power_kw": float(r["power_kw"]) if r["power_kw"] is not None else None,
            "feed_rate_tph": float(r["feed_rate_tph"]) if r["feed_rate_tph"] is not None else None,
            "vibration": float(r["vibration"]) if r["vibration"] is not None else None,
            "timestamp": r["timestamp"].isoformat(),
            "metrics": sub_metrics
        }

    # Trend history formatted
    trends = []
    for t in reversed(trend_rows):
        t_m = t["metrics_jsonb"] or {}
        if isinstance(t_m, str):
            t_m = json.loads(t_m)
        trends.append({
            "timestamp": t["timestamp"].strftime("%H:%M:%S"),
            "temperature": float(t["temperature"]) if t["temperature"] is not None else 0.0,
            "power_kw": float(t["power_kw"]) if t["power_kw"] is not None else 0.0,
            "feed_rate_tph": float(t["feed_rate_tph"]) if t["feed_rate_tph"] is not None else 0.0,
            "vibration": float(t["vibration"]) if t["vibration"] is not None else 0.0,
            "shell_temp_c": float(t_m.get("shell_temp_c", 314.0)),
            "kiln_rpm": float(t_m.get("kiln_rpm", 4.2))
        })

    return KilnStatusResponse(
        equipment_id=latest_kiln["equipment_id"] if latest_kiln else "KILN-01",
        status="RUNNING_OPTIMAL",
        burning_zone_temp_c=float(latest_kiln["temperature"]) if latest_kiln and latest_kiln["temperature"] else 1465.8,
        shell_temp_c=float(metrics.get("shell_temp_c", 315.6)),
        kiln_rpm=float(metrics.get("kiln_rpm", 4.2)),
        drive_power_kw=float(latest_kiln["power_kw"]) if latest_kiln and latest_kiln["power_kw"] else 690.4,
        feed_rate_tph=float(latest_kiln["feed_rate_tph"]) if latest_kiln and latest_kiln["feed_rate_tph"] else 248.0,
        hood_pressure_mbar=float(metrics.get("hood_pressure_mbar", -1.92)),
        secondary_air_temp_c=float(metrics.get("secondary_air_temp_c", 1025.5)),
        vibration_mms=float(latest_kiln["vibration"]) if latest_kiln and latest_kiln["vibration"] else 1.5,
        last_updated=latest_kiln["timestamp"] if latest_kiln else datetime.utcnow(),
        subsystems_snapshot=subsystems_dict,
        trend_history=trends
    )


@app.get("/logistics/gate-feed", response_model=List[GateLogisticsItem])
async def get_gate_logistics_feed(limit: int = Query(25, ge=1, le=100)):
    """
    Returns real-time vehicle entry and exit events from automated weighbridges WB-01 and WB-02.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch("""
            SELECT id, vehicle_no, vehicle_type, material_type, gate_type,
                   gross_weight_t, tare_weight_t, net_weight_t, rfid_tag,
                   driver_name, transporter, weighbridge_id, timestamp
            FROM gate_logistics
            ORDER BY timestamp DESC
            LIMIT $1;
        """, limit)

    return [
        GateLogisticsItem(
            id=str(r["id"]),
            vehicle_no=r["vehicle_no"],
            vehicle_type=r["vehicle_type"],
            material_type=r["material_type"],
            gate_type=r["gate_type"],
            gross_weight_t=float(r["gross_weight_t"]),
            tare_weight_t=float(r["tare_weight_t"]),
            net_weight_t=float(r["net_weight_t"]),
            rfid_tag=r["rfid_tag"],
            driver_name=r["driver_name"],
            transporter=r["transporter"],
            weighbridge_id=r["weighbridge_id"],
            timestamp=r["timestamp"]
        )
        for r in rows
    ]


@app.get("/production/daily-summary", response_model=List[DailyProductionItem])
async def get_daily_production_summary(days: int = Query(7, ge=1, le=30)):
    """
    Returns historical daily production aggregates, OEE %, and specific energy consumption.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch("""
            SELECT id, date, clinker_produced_mt, cement_ground_mt, bags_dispatched,
                   power_consumed_kwh, specific_energy_kwh_per_t, oee_percentage,
                   limestone_crushed_mt, coal_consumed_mt, fly_ash_consumed_mt
            FROM daily_production
            ORDER BY date DESC
            LIMIT $1;
        """, days)

    return [
        DailyProductionItem(
            id=str(r["id"]),
            date=r["date"],
            clinker_produced_mt=float(r["clinker_produced_mt"]),
            cement_ground_mt=float(r["cement_ground_mt"]),
            bags_dispatched=int(r["bags_dispatched"]),
            power_consumed_kwh=float(r["power_consumed_kwh"]),
            specific_energy_kwh_per_t=float(r["specific_energy_kwh_per_t"]),
            oee_percentage=float(r["oee_percentage"]),
            limestone_crushed_mt=float(r["limestone_crushed_mt"]) if r["limestone_crushed_mt"] is not None else 0.0,
            coal_consumed_mt=float(r["coal_consumed_mt"]) if r["coal_consumed_mt"] is not None else 0.0,
            fly_ash_consumed_mt=float(r["fly_ash_consumed_mt"]) if r["fly_ash_consumed_mt"] is not None else 0.0
        )
        for r in reversed(rows)
    ]


@app.get("/alarms/active", response_model=List[PlantAlarmItem])
async def get_active_alarms():
    """
    Returns active plant alarms requiring operator attention or acknowledgment.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch("""
            SELECT id, alarm_code, equipment_id, equipment_type, severity,
                   parameter, current_val, threshold_val, message, status,
                   acknowledged_by, created_at
            FROM plant_alarms
            WHERE status IN ('ACTIVE', 'ACKNOWLEDGED')
            ORDER BY 
                CASE severity 
                    WHEN 'CRITICAL' THEN 1 
                    WHEN 'WARNING' THEN 2 
                    ELSE 3 
                END,
                created_at DESC;
        """)

    return [
        PlantAlarmItem(
            id=str(r["id"]),
            alarm_code=r["alarm_code"],
            equipment_id=r["equipment_id"],
            equipment_type=r["equipment_type"],
            severity=r["severity"],
            parameter=r["parameter"],
            current_val=float(r["current_val"]),
            threshold_val=float(r["threshold_val"]),
            message=r["message"],
            status=r["status"],
            acknowledged_by=r["acknowledged_by"],
            created_at=r["created_at"]
        )
        for r in rows
    ]


@app.post("/alarms/{alarm_id}/acknowledge")
async def acknowledge_alarm(alarm_id: str, action: AlarmActionRequest):
    """
    Acknowledges an active alarm by an operator or control room engineer.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        result = await conn.execute("""
            UPDATE plant_alarms
            SET status = 'ACKNOWLEDGED',
                acknowledged_by = $1,
                acknowledged_at = CURRENT_TIMESTAMP
            WHERE id = $2::uuid;
        """, action.user_name, alarm_id)

    if result == "UPDATE 0":
        raise HTTPException(status_code=404, detail="Alarm not found")

    return {"status": "success", "message": f"Alarm {alarm_id} acknowledged by {action.user_name}"}


@app.post("/alarms/{alarm_id}/clear")
async def clear_alarm(alarm_id: str):
    """
    Clears an acknowledged or active alarm after maintenance or normal operating range restoration.
    """
    pool = get_db_pool()
    async with pool.acquire() as conn:
        result = await conn.execute("""
            UPDATE plant_alarms
            SET status = 'CLEARED',
                cleared_at = CURRENT_TIMESTAMP
            WHERE id = $1::uuid;
        """, alarm_id)

    if result == "UPDATE 0":
        raise HTTPException(status_code=404, detail="Alarm not found")

    return {"status": "success", "message": f"Alarm {alarm_id} cleared"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host=settings.HOST, port=settings.PORT, reload=settings.DEBUG)
