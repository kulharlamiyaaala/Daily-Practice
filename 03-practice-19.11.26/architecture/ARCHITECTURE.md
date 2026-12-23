# Rajesh Cements Enterprise Architecture & Technical Specification
## 3-Tier Microservices Monitoring & Management Platform

---

### 1. Executive Summary & System Overview

The **Rajesh Cements Platform** is an enterprise-grade Industrial IoT (IIoT), SCADA condition monitoring, and logistics management system designed specifically for heavy cement manufacturing plants. It provides a real-time digital twin of continuous cement manufacturing operations—from limestone crushing, raw grinding, pyroprocessing in the rotary kiln (1400–1500°C), clinker cooling, and ball milling, to automated weighbridge gross/tare logging and outbound cement dispatch.

```
+--------------------------------------------------------------------------------------------------------+
|                                  RAJESH CEMENTS ARCHITECTURE TIERS                                      |
|                                                                                                        |
|  [Edge & Subsystems]  --->  [Tier 2: Ingestion :8001]  --->  [Tier 3: PostgreSQL :5432]                |
|  Kiln, Mills, Weighbridge   (High-Throughput Write)         (rajesh_cements_db)                        |
|                                                                     |                                  |
|  [Tier 1: Dashboard :80]  <---  [Tier 2: Query Service :8000] <----+                                  |
|  React 19 + 3D Twin + Nginx     (Sub-10ms Analytics Read Path)                                         |
+--------------------------------------------------------------------------------------------------------+
```

---

### 2. Plant Subsystems & Process Specifications

#### A. Pyroprocessing & Rotary Kiln Core Island (`ROTARY_KILN`)
- **Burning Zone Temperature**: Controlled between 1400°C and 1500°C for optimal alite ($C_3S$) and belite ($C_2S$) clinker phase crystallization.
- **Kiln Drive**: Variable speed drive running at 3.5 to 4.5 RPM with torque and motor current monitoring (420A nominal, ~680 kW drive power).
- **Kiln Shell Temperature**: Continuous infrared line scanners scanning shell surface (280–350°C nominal). Spikes above 380°C indicate refractory brick degradation.
- **Hood Pressure**: Balanced draft maintained at -1.5 to -2.5 mbar.

#### B. Preheater 6-Stage Cyclone Suspension Tower (`PREHEATER_CYCLONE`)
- **Gas Outlet Temperature**: 300–330°C at top stage; rising to 850–900°C at bottom stage / calciner feed.
- **Flue Gas Composition**: $O_2$ ratio maintained at 2.5–3.5% and $CO$ kept $<0.1\%$ to ensure optimal combustion stoichiometry without thermal losses.
- **Differential Pressure**: 55–70 mbar across cyclone stages.

#### C. Raw Grinding Vertical Roller Mill (VRM) & Crusher (`RAW_MILL`, `CRUSHER_CONVEYOR`)
- **Throughput**: 250–320 Metric Tons/hour.
- **Differential Pressure**: 75–90 mbar across grinding table and separator.
- **Condition Monitoring**: Drive gearbox peak RMS vibration (warning at $>2.5$ mm/s, critical trip at $2.8$ mm/s) and motor current (140–160 A).

#### D. Clinker Grate Cooler (`CLINKER_COOLER`)
- Rapid quenching of 1450°C clinker down to $<100$°C discharge temperature via reciprocating hydraulic grate lanes (12–16 strokes/min).
- Heat recuperation: Secondary air delivered back to the kiln hood at 1000–1050°C; tertiary air to the calciner at 850–900°C.

#### E. Finished Cement Ball Mill & Packing Plant (`CEMENT_BALL_MILL`)
- Two-chamber ball mill output: 180–220 MT/h with Blaine fineness monitoring ($360–380 \text{ m}^2/\text{kg}$).
- Main trunnion and slide shoe bearing temperature monitoring ($<75$°C trip threshold).

#### F. Environmental Baghouse / Electrostatic Precipitator (`ESP_BAGHOUSE`)
- Continuous Opacity & Particulate Matter Emission Monitors: $<30 \text{ mg/Nm}^3$ statutory compliance limit (Rajesh Cements operates at 15–20 $\text{mg/Nm}^3$).

#### G. Entry & Exit Automated Weighbridge Logistics (`gate_logistics`)
- **Inbound Gate (WB-01)**: Raw materials (Limestone, Gypsum, Coal, Fly Ash). Gross weight recorded upon entry; tare weight recorded upon departure.
- **Outbound Gate (WB-02)**: Finished products (PPC/OPC 50kg Bags on 40-ton multi-axle trucks, Bulk OPC-53 cement tankers). Tare weight recorded on entry; gross weight recorded upon loaded dispatch.
- **Automated Net Payload**: Computed automatically as $\text{Gross} - \text{Tare}$ (Metric Tons).
- **RFID & ANPR**: Automatic vehicle number plate recognition and UHF RFID windscreen tag correlation.

---

### 3. Tiered Microservices Architecture

#### Tier 1: Presentation Tier (`rajesh-cements-dashboard`)
- **Engine**: React 19 + TypeScript 5.5 + Vite 5 + Tailwind CSS v4.
- **3D Digital Twin**: Powered by Three.js / React Three Fiber rendering the core clinker production island (Rotary Kiln with thermal heatmap shader, Preheater tower, Vertical Roller Mill, Reciprocating Cooler, Silos).
- **Telemetry Charts**: Real-time timeseries visualization of burning zone temperature, drive power, and vibration with dynamic threshold lines using Recharts.
- **Weighbridge Feed**: Real-time tabular event feed with turn-around time (TAT) indicators and material breakdown badges.
- **Hosting**: Production-tuned Nginx reverse proxy running on Port 80 with SPA fallback routing.

#### Tier 2: Application Tier (Dual FastAPI Python Microservices)
1. **`rajesh-cements-ingestion-service` (Port 8001)**:
   - Dedicated high-throughput write path optimized for industrial sensor bursts.
   - Built on FastAPI with asynchronous `asyncpg` connection pooling.
   - Pydantic v2 strict payload validation with automated dynamic alarm checking against industrial operating thresholds.
   - Endpoints:
     - `POST /api/v1/telemetry/ingest`
     - `POST /api/v1/logistics/gate-event`
     - `POST /api/v1/production/record`
2. **`rajesh-cements-query-service` (Port 8000)**:
   - Dedicated low-latency read path optimized for dashboard polling and sub-10ms response times.
   - Leverages pre-aggregated database views and optimized indexes.
   - Endpoints:
     - `GET /dashboard/kpis`
     - `GET /plant/kiln-status`
     - `GET /logistics/gate-feed`
     - `GET /production/daily-summary`
     - `GET /alarms/active`
     - `POST /alarms/{id}/acknowledge`
     - `POST /alarms/{id}/clear`

#### Tier 3: Data Tier (`rajesh_cements_db` on PostgreSQL 16)
- **Host**: PostgreSQL 16 on Port 5432 with `pgcrypto`, `uuid-ossp`, and `btree_gist` extensions.
- **Core Entities**:
  1. `plant_telemetry`: High-frequency timeseries data indexed with composite B-Tree and GIN indexes for JSONB equipment metrics.
  2. `gate_logistics`: Transactional weighbridge records with stored generated columns for net payload calculation.
  3. `daily_production`: Daily plant-level production tallies, specific energy consumption ($\text{kWh/MT}$), and Overall Equipment Effectiveness (OEE %).
  4. `plant_alarms`: Severity-graded alarm registry supporting operational acknowledge/clear workflows.
- **Performance Views**:
  - `v_latest_plant_status`: Latest SCADA telemetry snapshot for all plant equipment using `DISTINCT ON (equipment_id)`.
  - `v_active_alarms_summary`: Real-time alarm counts categorized by severity.
  - `v_today_logistics_kpi`: Today's aggregated truck throughput and tonnage.

---

### 4. High-Definition Visuals
- High-Definition SVG Diagram: [architecture-diagram.svg](file:///c:/practice 19.11.26/architecture/architecture-diagram.svg)
- Graphviz DOT Source: [architecture-diagram.dot](file:///c:/practice 19.11.26/architecture/architecture-diagram.dot)
- Database Extensions DDL: [01-extensions.sql](file:///c:/practice 19.11.26/database/01-extensions.sql)
- Database Schema DDL: [02-cements-schema.sql](file:///c:/practice 19.11.26/database/02-cements-schema.sql)
- Database Seed Data: [03-seed-data.sql](file:///c:/practice 19.11.26/database/03-seed-data.sql)
