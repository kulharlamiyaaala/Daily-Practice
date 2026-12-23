# High-Level Design (HLD): Azure Unused Resource Extraction & Approval-Based Deletion Automation

## 1. Executive Summary
This document defines the High-Level Design (HLD) for automating the discovery, reporting, approval, and safe deletion of unused or orphaned Microsoft Azure resources. The automation leverages the operator's local authenticated Azure CLI (`az login`) session to extract candidate resources into an auditable approval manifest and executes deletions **only** for items explicitly approved by resource owners or governance reviewers.

### Objectives
- **Cost Optimization:** Identify and reclaim orphaned or idle Azure resources (unattached disks, unassociated public IPs, orphaned NICs, empty NSGs, stale snapshots, empty resource groups).
- **Zero-Trust Safety:** Enforce a strict human-in-the-loop approval gate, dry-run validation, lock/tag protections, and pre-delete state re-verification.
- **Auditability:** Maintain immutable logs of every extraction, approval decision, and deletion outcome.
- **Low Friction:** Authenticate using the existing local `az login` context without requiring hardcoded credentials or immediate service principal provisioning.

---

## 2. Scope

### 2.1 In-Scope Resource Types
| Category | Resource Type | Unused / Orphaned Criteria |
| :--- | :--- | :--- |
| **Compute / Storage** | Managed Disks (`Microsoft.Compute/disks`) | `diskState == "Unattached"` and age $\ge$ threshold |
| **Compute / Storage** | Snapshots (`Microsoft.Compute/snapshots`) | Age $\ge$ retention threshold (e.g., 90 days) and not tagged for retention |
| **Networking** | Public IP Addresses (`Microsoft.Network/publicIPAddresses`) | `ipConfiguration == null` and `natGateway == null` |
| **Networking** | Network Interfaces (`Microsoft.Network/networkInterfaces`) | `virtualMachine == null` and `privateEndpoint == null` |
| **Networking** | Network Security Groups (`Microsoft.Network/networkSecurityGroups`) | `subnets` is empty and `networkInterfaces` is empty |
| **Governance** | Resource Groups (`Microsoft.Resources/resourceGroups`) | Zero child resources |

### 2.2 Out-of-Scope (Flagged for Manual Review Only)
- Stopped/Deallocated Virtual Machines (may be intentionally kept for DR or seasonal workloads).
- Databases, Storage Accounts with blobs, Key Vaults, and Production-tagged (`env=prod`) resources unless explicitly overridden.

---

## 3. High-Level Architecture

![High-Level Architecture](./docs/diagrams/01-high-level-architecture.png)

```mermaid
flowchart TD
    A["Operator Local Session (az login)"] --> B["Phase 1: Context & Guardrail Check"]
    B --> C["Phase 2: Unused Resource Extraction (Azure CLI / Resource Graph)"]
    C --> D["Filter Engine (Exclude Locks, Protected Tags, Grace Period)"]
    D --> E["Generate Approval Manifest (CSV / JSON)"]
    E --> F{"Human Approval Gate"}
    F -- "Rejected / Deferred" --> G["Skip & Log Decision"]
    F -- "Approved (APPROVE_DELETE)" --> H["Phase 3: Pre-Delete Re-Verification"]
    H --> I{"Still Unused & Unlocked?"}
    I -- "No (State Changed)" --> J["Abort Item & Log Warning"]
    I -- "Yes" --> K{"Dry-Run Mode?"}
    K -- "Yes" --> L["Simulate Delete & Log"]
    K -- "No" --> M["Execute az resource delete"]
    M --> N["Audit Log (JSONL) & Summary Report"]
```

---

## 4. Authentication & Authorization Model
- **Authentication:** Reuses the active local `az login` OAuth/MSAL token cache (`~/.azure/`). Before any operation, the automation validates `az account show` against an explicit **Subscription Allowlist** and **Tenant ID** to prevent accidental execution against the wrong environment.
- **RBAC Separation of Duties:**
  - **Extraction Phase:** Requires only `Reader` role at the subscription or resource group scope.
  - **Deletion Phase:** Requires `Contributor` (or a custom role with `*/delete` permissions on in-scope resource types).
- **Future CI/CD Path:** The CLI-based design can later be switched to `az login --service-principal` or Managed Identity in Azure DevOps / GitHub Actions with minimal script changes.

---

## 5. Safety, Governance & Risk Mitigation

| Risk | Mitigation Control |
| :--- | :--- |
| **Accidental deletion of active resources** | Pre-delete live state re-check immediately before `az resource delete` to ensure the resource was not attached after extraction. |
| **Deletion of protected/production assets** | Automatic exclusion of resources with `CanNotDelete` / `ReadOnly` Azure Resource Locks or exclusion tags (e.g., `DoNotDelete=true`, `Environment=Prod`). |
| **Deleting recently created/detached resources** | Configurable grace period (default: 14 days since creation/last modification). |
| **Wrong subscription targeted** | Mandatory subscription ID confirmation prompt and allowlist check before extraction and deletion. |
| **Lack of accountability** | Approval manifest requires `ApprovalStatus = APPROVED`, `ApprovedBy`, and `ApprovalTicket` (e.g., Jira/ServiceNow ID); every action is written to an append-only JSONL audit log. |
| **Bulk failure or throttling** | Dry-run (`-WhatIf`) mode enabled by default; per-resource error isolation so one failure does not halt or corrupt remaining items. |

---

## 6. Operational Workflow
1. **Extract:** Operator runs the extraction script using their `az login` session. Output is saved to `output/unused-resources-<timestamp>.csv`.
2. **Review & Approve:** Resource owners or FinOps/CloudOps leads review the CSV (or PR/ITSM attachment), set `ApprovalStatus` to `APPROVED` (or `REJECTED`), and populate `ApprovedBy` and `ApprovalTicket`.
3. **Dry-Run:** Operator runs the deletion script in `-WhatIf` mode against the approved CSV to verify target IDs and current state.
4. **Execute:** Operator runs the deletion script with `-Execute` (after confirming the subscription), generating a final execution status CSV and JSONL audit log.
