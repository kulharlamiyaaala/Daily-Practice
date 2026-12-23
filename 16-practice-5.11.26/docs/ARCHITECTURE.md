# Architecture & Engineering Specifications

This document outlines the Low-Level & High-Level Architecture for the **Azure App Registration & Service Principal Credential Expiry Monitoring Automation**.

---

## 1. High-Level Architecture (HLD)

The solution is an event-driven serverless architecture built on native Azure services and Microsoft Graph API.

> **Graphviz DOT Source:** The complete Graphviz DOT diagram specification is available in [`docs/architecture.dot`](file:///c:/practice%205.11.26/docs/architecture.dot). You can render it via Graphviz CLI (`dot -Tpng docs/architecture.dot -o docs/architecture.png`) or any online Graphviz viewer.

```mermaid
flowchart TD
    subgraph TriggerLayer ["1. Trigger Layer"]
        REC["Recurrence Trigger<br/>Daily 06:00 UTC"]
    end

    subgraph SecurityLayer ["2. Security & Identity Layer"]
        MI["User-Assigned Managed Identity<br/>(id-appmon-prod-scanner)<br/>Scope: Application.Read.All"]
        KV[("Azure Key Vault<br/>(kv-appmon-prod-100)<br/>RBAC Protected")]
    end

    subgraph ComputeLayer ["3. Orchestration Engine"]
        LA["Azure Logic App (Consumption)<br/>(la-appmon-prod-100)"]
    end

    subgraph GraphLayer ["4. Azure Entra ID Platform"]
        GRAPH["Microsoft Graph API v1.0<br/>/v1.0/applications?$top=100"]
    end

    subgraph RemediationLayer ["5. ITSM & Incident Management"]
        SNOW["ServiceNow Incident API<br/>Table: incident"]
    end

    subgraph AlertLayer ["6. Multi-Channel Notifications"]
        TEAMS["Microsoft Teams Channel<br/>Adaptive Card v1.4"]
        EMAIL["Office 365 Exchange<br/>Owner & DL HTML Alert"]
    end

    subgraph ObsLayer ["7. Audit & Observability"]
        LAW[("Log Analytics Workspace<br/>(law-appmon-prod-100)")]
    end

    REC --> LA
    MI -.->|Authenticates| LA
    LA -->|Read Credentials| KV
    LA -->|Fetch 100 Apps| GRAPH
    LA -->|Deduplicate & Create Ticket| SNOW
    LA -->|Post Alert Card| TEAMS
    LA -->|Dispatch Email| EMAIL
    LA -.->|Workflow Runtime Logs| LAW
```

---

## 2. Low-Level Design (LLD)

### 2.1 Credential Date Math

For every secret in `passwordCredentials` or certificate in `keyCredentials`:

```text
CurrentUtcTicks   = ticks(utcNow())
ExpirationTicks   = ticks(credential.endDateTime)
TicksDifference   = sub(ExpirationTicks, CurrentUtcTicks)

// 1 second = 10,000,000 ticks. 1 day = 86,400 seconds.
RemainingDays     = div(div(div(TicksDifference, 10000000), 86400), 1)
```

### 2.2 Alert Eligibility Matrix

| Metric Value (`RemainingDays`) | Action Taken | Rationale |
| :--- | :--- | :--- |
| `> 15` | **Skip** | Credential is safe; within acceptable lifecycle. |
| `15` | **Incident Created + Alerts Sent** | First warning threshold (2-week advance warning). |
| `7` | **Work Notes Updated + Alert Sent** | Second warning threshold (1-week advance warning). |
| `3` | **Work Notes Updated + Alert Sent** | High urgency reminder. |
| `1` | **Work Notes Updated + Alert Sent** | Critical Sev-1 emergency reminder (24 hours left). |
| `0` | **Escalation / Emergency Alert** | Last day of validity. |
| `< 0` | **Ignored** | Already expired; handled by decommission workflow. |

---

## 3. ServiceNow Deduplication Strategy

To eliminate duplicate ticket creation:

1. **Unique Fingerprint (Correlation ID):**
   ```text
   correlation_id = <ApplicationId>_<KeyId>_<ExpiryDate_YYYYMMDD>
   ```
2. **Pre-Creation Check (Query):**
   ```http
   GET /api/now/table/incident?sysparm_query=correlation_id=<UniqueFingerprint>^stateNOT IN6,7&sysparm_fields=sys_id,number
   ```
   *(States 6 = Resolved, 7 = Closed)*

3. **Branching Condition:**
   - If `length(result) == 0`: **POST** new incident to `/api/now/table/incident`.
   - If `length(result) > 0`: **PATCH** `/api/now/table/incident/{sys_id}` with updated reminder note.

---

## 4. Security & RBAC Matrix

| Principal | Resource Target | Role / Permission | Purpose |
| :--- | :--- | :--- | :--- |
| **Deployer / DevOps** | Resource Group | `Contributor` | Deploy Terraform & ARM resources |
| **Deployer / DevOps** | Key Vault | `Key Vault Administrator` | Store ServiceNow tokens & Webhooks |
| **Managed Identity** | Microsoft Graph | `Application.Read.All` | Read application credentials & owners |
| **Managed Identity** | Key Vault | `Key Vault Secrets User` | Read ServiceNow & Teams secrets at runtime |
| **Logic App** | Log Analytics | Diagnostic Metric Publisher | Stream execution & error logs |

