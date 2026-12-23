# Rajesh Cements • 3-Tier Enterprise SCADA Monitoring & Logistics Platform

An enterprise-grade, full-stack Industrial IoT (IIoT), SCADA machinery condition monitoring, digital twin, and automated weighbridge management platform engineered for **Rajesh Cements Ltd**.

---

## 🏗️ Architecture & High-Definition Diagram

![Architecture Diagram](architecture/architecture-diagram.svg)

- **Vector Diagram (SVG)**: [architecture-diagram.svg](architecture/architecture-diagram.svg)
- **Graphviz Source (DOT)**: [architecture-diagram.dot](architecture/architecture-diagram.dot)
- **Detailed Architectural Specification**: [ARCHITECTURE.md](architecture/ARCHITECTURE.md)

---

## 🏭 Plant Subsystems & Industrial Context

| Subsystem Tag | Equipment Name | Monitored Operating Range | Safety Trip Limit |
|---|---|---|---|
| `KILN-01` | **Rotary Kiln (Core Island)** | Burning Zone: 1400–1500°C, Speed: 3.8–4.4 RPM, Shell: 280–340°C | Burning Zone > 1485°C, Shell > 380°C |
| `PREHTR-01` | **6-Stage Preheater Cyclone** | Bottom Temp: 850–900°C, Top Gas: 300–330°C, $O_2$: 2.5–3.5% | $O_2$ > 4.5%, $CO$ > 0.15% |
| `RAWMILL-01` | **Vertical Roller Mill (VRM)** | Feed: 250–320 T/h, DP: 75–90 mbar, Power: ~2950 kW | Vibration > 2.80 mm/s |
| `CRUSHER-01` | **Crusher & Incline Conveyors** | Throughput: 400–500 T/h, Motor: 130–160 A | Vibration > 4.50 mm/s |
| `COOLER-01` | **Clinker Grate Cooler** | Grate: 12–16 strokes/min, Sec. Air: 1000–1050°C | Clinker Discharge > 115°C |
| `CEMENTMILL-01`| **Cement Ball Mill Line 1** | Output: 180–220 T/h, Blaine: 360–380 $\text{m}^2/\text{kg}$ | Bearing Temp > 75°C |
| `SILO-CLINKER-01`| **Clinker & Fly Ash Silos** | Stock level % (Radar ultrasonic gauging) | High level > 92% |
| `ESP-01` | **ESP / Baghouse Emission Stack** | Dust: 15–20 $\text{mg/Nm}^3$ | Statutory limit: 30 $\text{mg/Nm}^3$ |
| `WB-01 / WB-02`| **Automated Weighbridges** | Inbound raw materials (Limestone, Coal, Gypsum) & Outbound cement (Bags/Bulk) | Gross - Tare = Net Payload |

---

## 📦 Directory Structure

```
.
├── architecture/
│   ├── architecture-diagram.dot         # Graphviz architecture diagram source
│   ├── architecture-diagram.svg         # High-definition vector architecture visual
│   └── ARCHITECTURE.md                  # Comprehensive architectural specification
├── database/
│   ├── 01-extensions.sql                # pgcrypto, uuid-ossp, btree_gist extensions
│   ├── 02-cements-schema.sql            # Core DDL tables, views, and indexes
│   └── 03-seed-data.sql                 # Realistic plant machinery & logistics seed data
├── services/
│   ├── ingestion-service/               # High-throughput write path (FastAPI :8001)
│   │   ├── main.py                      # Telemetry, gate event & production ingest endpoints
│   │   ├── models.py                    # Pydantic v2 strict schemas & validators
│   │   ├── database.py                  # asyncpg asynchronous connection pooling
│   │   ├── config.py                    # Environment settings & alarm thresholds
│   │   ├── requirements.txt
│   │   └── Dockerfile
│   └── query-service/                   # Low-latency read path (FastAPI :8000)
│       ├── main.py                      # KPIs, 3D Twin telemetry, gate feeds, active alarms
│       ├── database.py                  # asyncpg read connection pool
│       ├── config.py
│       ├── requirements.txt
│       └── Dockerfile
├── dashboard/                           # Presentation Tier (React 19 + TypeScript + Vite)
│   ├── src/
│   │   ├── components/
│   │   │   ├── DigitalTwin3D.tsx        # Three.js 3D Interactive Plant Digital Twin
│   │   │   ├── KilnSensorCharts.tsx     # Timeseries charts for Temp, Power, and Feed
│   │   │   ├── GateLogisticsFeed.tsx    # Live ANPR/RFID weighbridge vehicle feed
│   │   │   ├── KpiStrip.tsx             # Daily MT, OEE, specific energy metric strip
│   │   │   ├── AlarmsTable.tsx          # Real-time alarms with Ack/Clear actions
│   │   │   └── ProductionSummary.tsx    # 7-day clinker/cement production & energy
│   │   ├── types.ts                     # TypeScript data interfaces
│   │   ├── api.ts                       # Backend query service consumer & fallback data
│   │   ├── App.tsx
│   │   └── main.tsx
│   ├── nginx.conf                       # Production Nginx reverse proxy configuration
│   ├── package.json
│   ├── vite.config.ts
│   └── Dockerfile
├── terraform/                           # Infrastructure as Code (Azure / Multi-Tier)
│   ├── main.tf                          # VNet, Subnet, 3 NSGs, 3 VMs, Static Public IPs
│   ├── variables.tf
│   ├── outputs.tf                       # Connection strings & public URLs
│   ├── terraform.tfvars.example
│   └── scripts/
│       ├── setup-db.sh                  # Zero-touch PostgreSQL 16 automated installer
│       ├── setup-backend.sh             # Zero-touch Dual FastAPI systemd installer
│       └── setup-frontend.sh            # Zero-touch Nginx reverse proxy installer
└── docker-compose.yml                   # 1-Command local execution across all 3 tiers
```

---

## 🚀 Quickstart via Docker Compose

To boot up all 3 tiers (PostgreSQL 16, Ingestion Service, Query Service, and React 19 Dashboard) simultaneously:

```bash
docker compose up -d --build
```

Access the components:
- **Presentation Dashboard**: [http://localhost:80](http://localhost:80)
- **Query Microservice API (Docs)**: [http://localhost:8000/docs](http://localhost:8000/docs)
- **Ingestion Microservice API (Docs)**: [http://localhost:8001/docs](http://localhost:8001/docs)
- **PostgreSQL Database**: `localhost:5432` (`rajesh_cements_db`)

---

## 📡 API Reference & Ingestion Examples

### 1. Ingest SCADA Telemetry (`POST /api/v1/telemetry/ingest` on Port 8001)

```bash
curl -X POST http://localhost:8001/api/v1/telemetry/ingest \
  -H "Content-Type: application/json" \
  -d '{
    "equipment_id": "KILN-01",
    "equipment_type": "ROTARY_KILN",
    "temperature": 1466.5,
    "power_kw": 692.0,
    "feed_rate_tph": 248.5,
    "vibration": 1.52,
    "metrics_jsonb": {
      "shell_temp_c": 316.0,
      "kiln_rpm": 4.22,
      "secondary_air_temp_c": 1026.0
    }
  }'
```
*Note: If `temperature >= 1485°C`, the Ingestion Service automatically detects this and records an active alarm in `plant_alarms`!*

### 2. Log Vehicle Gate Event (`POST /api/v1/logistics/gate-event` on Port 8001)

```bash
curl -X POST http://localhost:8001/api/v1/logistics/gate-event \
  -H "Content-Type: application/json" \
  -d '{
    "vehicle_no": "RJ-14-GA-5102",
    "vehicle_type": "LIMESTONE_DUMPER",
    "material_type": "LIMESTONE",
    "gate_type": "ENTRY",
    "gross_weight_t": 49.20,
    "tare_weight_t": 16.20,
    "rfid_tag": "RFID-LS-99101",
    "driver_name": "Ramesh Gurjar",
    "transporter": "Rajesh Mine Logistics",
    "weighbridge_id": "WB-01"
  }'
```

### 3. Query Real-Time Dashboard KPIs (`GET /dashboard/kpis` on Port 8000)

```bash
curl -s http://localhost:8000/dashboard/kpis | jq .
```

---

## ☁️ Cloud Infrastructure Deployment (Terraform)

Deploy all 3 tiers into Microsoft Azure (with automatic private subnet, 3 NSGs, static public IPs, auto-generated 4096-bit SSH keys, and zero-touch bootstrap scripts):

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform plan
terraform apply -auto-approve
```

Outputs will display:
- `frontend_public_url`: Web link to open the dashboard
- `backend_query_api_url`: Port 8000 URL
- `backend_ingest_api_url`: Port 8001 URL
- `ssh_private_key_path`: `rajesh_cements_rsa.pem`
- `ssh_connection_commands`: Pre-formatted SSH strings for database, backend, and frontend VMs.
