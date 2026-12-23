import json
import logging
from contextlib import asynccontextmanager
from typing import List, Optional

from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware

from config import settings
from database import init_db_pool, close_db_pool, get_db_pool
from models import (
    TelemetryIngestRequest,
    LogisticsGateEventRequest,
    ProductionRecordRequest,
    IngestResponse,
    HealthResponse
)

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] [%(name)s]: %(message)s"
)
logger = logging.getLogger("rajesh-cements.ingestion")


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
    title="Rajesh Cements - Telemetry & Logistics Ingestion Microservice",
    description="High-throughput asynchronous ingestion API for SCADA industrial sensors, gate weighbridges, and daily production records.",
    version="1.0.0",
    lifespan=lifespan
)

# Enable CORS for dashboard and edge integrations
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# -----------------------------------------------------------------------------
# Automated Alarm Detection Engine
# -----------------------------------------------------------------------------
async def evaluate_and_trigger_alarms(pool, req: TelemetryIngestRequest) -> int:
    """Evaluates telemetry values against industrial thresholds and generates alarm entries."""
    triggered_count = 0
    alarms_to_insert = []

    # 1. Rotary Kiln Burning Zone Temperature Check
    if req.equipment_type == 'ROTARY_KILN' and req.temperature is not None:
        if req.temperature >= settings.KILN_TEMP_CRITICAL_C:
            alarms_to_insert.append((
                'ALM-KLN-CRIT-01', req.equipment_id, req.equipment_type, 'CRITICAL',
                'burning_zone_temp', req.temperature, settings.KILN_TEMP_CRITICAL_C,
                f"Burning zone temperature {req.temperature:.1f}°C breached CRITICAL threshold ({settings.KILN_TEMP_CRITICAL_C}°C)!"
            ))
        elif req.temperature >= settings.KILN_TEMP_WARNING_C:
            alarms_to_insert.append((
                'ALM-KLN-WARN-01', req.equipment_id, req.equipment_type, 'WARNING',
                'burning_zone_temp', req.temperature, settings.KILN_TEMP_WARNING_C,
                f"Burning zone temperature {req.temperature:.1f}°C exceeded WARNING threshold ({settings.KILN_TEMP_WARNING_C}°C)."
            ))

    # 2. Raw Mill Gearbox Vibration Check
    if req.equipment_type == 'RAW_MILL' and req.vibration is not None:
        if req.vibration >= settings.RAW_MILL_VIBRATION_CRITICAL:
            alarms_to_insert.append((
                'ALM-RML-CRIT-02', req.equipment_id, req.equipment_type, 'CRITICAL',
                'vibration', req.vibration, settings.RAW_MILL_VIBRATION_CRITICAL,
                f"Raw mill drive vibration {req.vibration:.2f} mm/s exceeded trip threshold ({settings.RAW_MILL_VIBRATION_CRITICAL} mm/s)!"
            ))
        elif req.vibration >= settings.RAW_MILL_VIBRATION_WARNING:
            alarms_to_insert.append((
                'ALM-RML-WARN-02', req.equipment_id, req.equipment_type, 'WARNING',
                'vibration', req.vibration, settings.RAW_MILL_VIBRATION_WARNING,
                f"Raw mill drive vibration {req.vibration:.2f} mm/s is elevated."
            ))

    # 3. ESP Stack Dust Concentration Check
    if req.equipment_type == 'ESP_BAGHOUSE' and req.metrics_jsonb:
        dust = req.metrics_jsonb.get('dust_concentration_mg_nm3')
        if dust is not None and float(dust) >= settings.ESP_DUST_LIMIT_MG_NM3:
            alarms_to_insert.append((
                'ALM-ESP-CRIT-03', req.equipment_id, req.equipment_type, 'CRITICAL',
                'dust_concentration_mg_nm3', float(dust), settings.ESP_DUST_LIMIT_MG_NM3,
                f"Stack emission dust {dust} mg/Nm³ exceeded statutory environmental limit ({settings.ESP_DUST_LIMIT_MG_NM3} mg/Nm³)."
            ))

    if alarms_to_insert:
        insert_alarm_sql = """
            INSERT INTO plant_alarms 
            (alarm_code, equipment_id, equipment_type, severity, parameter, current_val, threshold_val, message, status)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, 'ACTIVE');
        """
        async with pool.acquire() as conn:
            for alarm in alarms_to_insert:
                await conn.execute(insert_alarm_sql, *alarm)
                triggered_count += 1
                logger.warning(f"Industrial Alarm Triggered: [{alarm[3]}] {alarm[7]}")

    return triggered_count


# -----------------------------------------------------------------------------
# API Endpoints
# -----------------------------------------------------------------------------

@app.get("/health", response_model=HealthResponse)
async def health_check():
    """Service health and database connection probe."""
    db_ok = False
    try:
        pool = get_db_pool()
        async with pool.acquire() as conn:
            val = await conn.fetchval("SELECT 1;")
            db_ok = (val == 1)
    except Exception as e:
        logger.error(f"Health check database ping failed: {e}")

    return HealthResponse(
        status="healthy" if db_ok else "degraded",
        service=settings.SERVICE_NAME,
        database_connected=db_ok
    )


@app.post("/api/v1/telemetry/ingest", response_model=IngestResponse, status_code=status.HTTP_201_CREATED)
async def ingest_telemetry(payload: TelemetryIngestRequest):
    """
    Ingests continuous SCADA telemetry for plant machinery (Rotary Kiln, Mills, Cyclones, Silos).
    Automatically checks process limits and records active alarms when safety bounds are exceeded.
    """
    try:
        pool = get_db_pool()
        insert_sql = """
            INSERT INTO plant_telemetry 
            (equipment_id, equipment_type, timestamp, temperature, pressure, power_kw, feed_rate_tph, vibration, metrics_jsonb)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9::jsonb)
            RETURNING id;
        """
        metrics_str = json.dumps(payload.metrics_jsonb or {})

        async with pool.acquire() as conn:
            record_id = await conn.fetchval(
                insert_sql,
                payload.equipment_id,
                payload.equipment_type,
                payload.timestamp,
                payload.temperature,
                payload.pressure,
                payload.power_kw,
                payload.feed_rate_tph,
                payload.vibration,
                metrics_str
            )

        # Check for automated alarm conditions
        alarms_count = await evaluate_and_trigger_alarms(pool, payload)

        return IngestResponse(
            status="success",
            message=f"Telemetry recorded for {payload.equipment_id}",
            record_id=str(record_id),
            alarms_triggered=alarms_count
        )
    except Exception as e:
        logger.error(f"Failed to ingest telemetry: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Telemetry ingestion failed: {str(e)}"
        )


@app.post("/api/v1/logistics/gate-event", response_model=IngestResponse, status_code=status.HTTP_201_CREATED)
async def ingest_gate_event(payload: LogisticsGateEventRequest):
    """
    Records vehicle gate entry or exit at weighbridges (WB-01 / WB-02) with RFID and weigh scales.
    Net weight is automatically calculated and stored by the database schema.
    """
    try:
        pool = get_db_pool()
        insert_sql = """
            INSERT INTO gate_logistics 
            (vehicle_no, vehicle_type, material_type, gate_type, gross_weight_t, tare_weight_t, rfid_tag, driver_name, transporter, weighbridge_id, timestamp)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
            RETURNING id;
        """
        async with pool.acquire() as conn:
            record_id = await conn.fetchval(
                insert_sql,
                payload.vehicle_no,
                payload.vehicle_type,
                payload.material_type,
                payload.gate_type,
                payload.gross_weight_t,
                payload.tare_weight_t,
                payload.rfid_tag,
                payload.driver_name,
                payload.transporter,
                payload.weighbridge_id,
                payload.timestamp
            )

        return IngestResponse(
            status="success",
            message=f"Gate {payload.gate_type} logged for vehicle {payload.vehicle_no}",
            record_id=str(record_id)
        )
    except Exception as e:
        logger.error(f"Failed to ingest gate event: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Gate event ingestion failed: {str(e)}"
        )


@app.post("/api/v1/production/record", response_model=IngestResponse, status_code=status.HTTP_201_CREATED)
async def record_daily_production(payload: ProductionRecordRequest):
    """
    Upserts daily production totals, clinker output, finished cement grinding, energy, and OEE.
    """
    try:
        pool = get_db_pool()
        upsert_sql = """
            INSERT INTO daily_production 
            (date, clinker_produced_mt, cement_ground_mt, bags_dispatched, power_consumed_kwh, oee_percentage, limestone_crushed_mt, coal_consumed_mt, fly_ash_consumed_mt, updated_at)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, CURRENT_TIMESTAMP)
            ON CONFLICT (date) DO UPDATE SET
                clinker_produced_mt = EXCLUDED.clinker_produced_mt,
                cement_ground_mt = EXCLUDED.cement_ground_mt,
                bags_dispatched = EXCLUDED.bags_dispatched,
                power_consumed_kwh = EXCLUDED.power_consumed_kwh,
                oee_percentage = EXCLUDED.oee_percentage,
                limestone_crushed_mt = EXCLUDED.limestone_crushed_mt,
                coal_consumed_mt = EXCLUDED.coal_consumed_mt,
                fly_ash_consumed_mt = EXCLUDED.fly_ash_consumed_mt,
                updated_at = CURRENT_TIMESTAMP
            RETURNING id;
        """
        async with pool.acquire() as conn:
            record_id = await conn.fetchval(
                upsert_sql,
                payload.date,
                payload.clinker_produced_mt,
                payload.cement_ground_mt,
                payload.bags_dispatched,
                payload.power_consumed_kwh,
                payload.oee_percentage,
                payload.limestone_crushed_mt,
                payload.coal_consumed_mt,
                payload.fly_ash_consumed_mt
            )

        return IngestResponse(
            status="success",
            message=f"Production record saved for date {payload.date.isoformat()}",
            record_id=str(record_id)
        )
    except Exception as e:
        logger.error(f"Failed to record production: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Production record save failed: {str(e)}"
        )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host=settings.HOST, port=settings.PORT, reload=settings.DEBUG)
