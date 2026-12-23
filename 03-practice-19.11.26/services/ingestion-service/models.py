from datetime import datetime, date
from typing import Optional, Dict, Any, Literal
from pydantic import BaseModel, Field, field_validator


EquipmentTypeLiteral = Literal[
    'ROTARY_KILN',
    'RAW_MILL',
    'CRUSHER_CONVEYOR',
    'PREHEATER_CYCLONE',
    'CLINKER_COOLER',
    'CEMENT_BALL_MILL',
    'SILO_STORAGE',
    'ESP_BAGHOUSE'
]

VehicleTypeLiteral = Literal[
    'LIMESTONE_DUMPER',
    'COAL_BULKER',
    'FLY_ASH_TANKER',
    'GYPSUM_TRUCK',
    'CEMENT_BAG_TRUCK',
    'BULK_CEMENT_TANKER',
    'SERVICE_VEHICLE'
]

GateTypeLiteral = Literal['ENTRY', 'EXIT']


class TelemetryIngestRequest(BaseModel):
    equipment_id: str = Field(..., example="KILN-01", description="Unique equipment tag in plant DCS/SCADA")
    equipment_type: EquipmentTypeLiteral = Field(..., description="Classification of plant machinery")
    timestamp: Optional[datetime] = Field(default_factory=datetime.utcnow, description="UTC event timestamp")
    temperature: Optional[float] = Field(None, ge=-50.0, le=2000.0, description="Process temperature (°C)")
    pressure: Optional[float] = Field(None, description="Differential or static pressure (mbar)")
    power_kw: Optional[float] = Field(None, ge=0.0, description="Active motor drive power (kW)")
    feed_rate_tph: Optional[float] = Field(None, ge=0.0, description="Throughput / feed rate (T/h)")
    vibration: Optional[float] = Field(None, ge=0.0, description="Peak RMS vibration (mm/s)")
    metrics_jsonb: Optional[Dict[str, Any]] = Field(default_factory=dict, description="Arbitrary machinery telemetry JSON payload")


class LogisticsGateEventRequest(BaseModel):
    vehicle_no: str = Field(..., example="RJ-14-GA-5102", description="License registration plate number")
    vehicle_type: VehicleTypeLiteral = Field(..., description="Vehicle cargo chassis category")
    material_type: str = Field(..., example="LIMESTONE", description="Commodity type")
    gate_type: GateTypeLiteral = Field(..., description="ENTRY or EXIT gate barrier")
    gross_weight_t: float = Field(0.0, ge=0.0, le=120.0, description="Gross weighbridge scale reading (Tons)")
    tare_weight_t: float = Field(0.0, ge=0.0, le=120.0, description="Empty tare vehicle weight (Tons)")
    rfid_tag: Optional[str] = Field(None, example="RFID-LS-99101", description="Vehicle RFID transponder ID")
    driver_name: Optional[str] = Field(None, example="Ramesh Gurjar")
    transporter: Optional[str] = Field(None, example="Rajesh Mine Logistics")
    weighbridge_id: Optional[str] = Field("WB-01", example="WB-01")
    timestamp: Optional[datetime] = Field(default_factory=datetime.utcnow)

    @field_validator("vehicle_no")
    @classmethod
    def clean_vehicle_no(cls, v: str) -> str:
        return v.strip().upper()


class ProductionRecordRequest(BaseModel):
    date: date = Field(..., description="Production date (YYYY-MM-DD)")
    clinker_produced_mt: float = Field(..., ge=0.0, description="Metric tons of clinker discharged from cooler")
    cement_ground_mt: float = Field(..., ge=0.0, description="Metric tons of finished cement ground")
    bags_dispatched: int = Field(0, ge=0, description="50kg bags packed and dispatched")
    power_consumed_kwh: float = Field(..., ge=0.0, description="Total plant electricity consumption (kWh)")
    oee_percentage: float = Field(..., ge=0.0, le=100.0, description="Plant Overall Equipment Effectiveness (%)")
    limestone_crushed_mt: Optional[float] = Field(0.0, ge=0.0)
    coal_consumed_mt: Optional[float] = Field(0.0, ge=0.0)
    fly_ash_consumed_mt: Optional[float] = Field(0.0, ge=0.0)


class IngestResponse(BaseModel):
    status: str = "success"
    message: str
    record_id: Optional[str] = None
    alarms_triggered: int = 0
    timestamp: datetime = Field(default_factory=datetime.utcnow)


class HealthResponse(BaseModel):
    status: str
    service: str
    database_connected: bool
    timestamp: datetime = Field(default_factory=datetime.utcnow)
