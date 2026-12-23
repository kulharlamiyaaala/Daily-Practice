# Low-Level Design (LLD): Azure Unused Resource Extraction & Approval-Based Deletion Automation

## 1. Environment & Prerequisites
- **Runtime:** Windows PowerShell 5.1+ / PowerShell 7+ (or Python 3.10+ using `subprocess` / `azure-cli`).
- **Azure CLI:** `az` CLI `>= 2.50.0` with active local `az login` session.
  - Verified local context example:
    - **Subscription:** `Azure subscription 1` (`13bbefe1-5ba8-44a8-9603-1cf5e1ba6b27`)
    - **Tenant:** `Default Directory` (`d04dbd2f-94ee-477f-88ed-1f749cbdc73b`)
- **Optional Extension:** `az extension add --name resource-graph` (recommended for large subscriptions with >1,000 resources).

---

## 2. Project Directory Structure

```text
c:\practice 51226\
├── config\
│   └── settings.json                  # Subscription allowlist, thresholds, excluded tags/RGs
├── scripts\
│   ├── 01-extract-unused.ps1          # Discovery, filtering, and CSV manifest generation
│   └── 02-delete-approved.ps1         # Pre-flight validation, dry-run, and approved deletion
├── output\
│   ├── unused-resources-<ts>.csv      # Extracted candidates & approval input
│   └── deletion-results-<ts>.csv      # Post-execution status report
└── logs\
    └── audit-<ts>.jsonl               # Immutable per-action audit trail
```

---

## 3. Configuration Schema (`config/settings.json`)

```json
{
  "allowedSubscriptionIds": [
    "13bbefe1-5ba8-44a8-9603-1cf5e1ba6b27"
  ],
  "minAgeDays": 14,
  "snapshotRetentionDays": 90,
  "excludedResourceGroups": [
    "rg-shared-network-prod",
    "rg-security-core"
  ],
  "excludedTags": {
    "DoNotDelete": ["true", "yes", "1"],
    "Environment": ["prod", "production"]
  },
  "maxDeleteBatchSize": 50,
  "retryCount": 3,
  "retryDelaySeconds": 5
}
```

---

## 4. Data Contracts

### 4.1 Approval Manifest CSV (`output/unused-resources-<ts>.csv`)
| Column | Type | Populated By | Description |
| :--- | :--- | :--- | :--- |
| `ResourceId` | String | Script 01 | Full ARM Resource ID (`/subscriptions/...`) |
| `ResourceName` | String | Script 01 | Resource display name |
| `ResourceType` | String | Script 01 | ARM type (e.g., `Microsoft.Compute/disks`) |
| `ResourceGroup` | String | Script 01 | Containing Resource Group |
| `Location` | String | Script 01 | Azure region |
| `SubscriptionId` | String | Script 01 | Target Subscription GUID |
| `ReasonUnused` | String | Script 01 | Detection rule matched (e.g., `UnattachedDisk`) |
| `AgeDays` | Integer | Script 01 | Days since `timeCreated` (if available) |
| `Tags` | JSON String | Script 01 | Flattened resource tags |
| `HasLock` | Boolean | Script 01 | `true` if `CanNotDelete` or `ReadOnly` lock exists |
| `ApprovalStatus` | Enum | **Reviewer** | Default `PENDING`; set to `APPROVED` or `REJECTED` |
| `ApprovedBy` | String | **Reviewer** | Approver email / UPN |
| `ApprovalTicket` | String | **Reviewer** | Change/ITSM ticket reference (e.g., `CHG-1042`) |

### 4.2 Audit Log (`logs/audit-<ts>.jsonl`)
Each line is a JSON object:
```json
{
  "timestampUtc": "2026-12-05T17:20:00Z",
  "operator": "kulhar2100@b18g122.online",
  "subscriptionId": "13bbefe1-5ba8-44a8-9603-1cf5e1ba6b27",
  "action": "DELETE_RESOURCE",
  "mode": "DRY_RUN",
  "resourceId": "/subscriptions/.../disks/orphan-disk-01",
  "approvalTicket": "CHG-1042",
  "approvedBy": "owner@company.com",
  "status": "SKIPPED_DRY_RUN",
  "message": "Pre-flight checks passed; skipped due to dry-run mode."
}
```

---

## 5. Extraction Logic (`01-extract-unused.ps1`)

### Step 5.1: Verify `az login` & Subscription Context
```powershell
$account = az account show --output json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "az login session not found or expired." }
if ($settings.allowedSubscriptionIds -notcontains $account.id) {
    throw "Subscription $($account.id) is not in allowedSubscriptionIds."
}
```

### Step 5.2: Fetch Resource Locks
```powershell
$locks = az lock list --output json | ConvertFrom-Json
# Build lookup set of locked scopes (subscription, RG, or resource ID)
```

### Step 5.3: Resource-Specific Discovery Queries
1. **Unattached Managed Disks:**
   ```powershell
   az disk list --query "[?diskState=='Unattached'].{id:id, name:name, rg:resourceGroup, location:location, timeCreated:timeCreated, tags:tags}" -o json
   ```
2. **Orphaned Public IPs:**
   ```powershell
   az network public-ip list --query "[?ipConfiguration==null && natGateway==null].{id:id, name:name, rg:resourceGroup, location:location, tags:tags}" -o json
   ```
3. **Orphaned Network Interfaces (NICs):**
   ```powershell
   az network nic list --query "[?virtualMachine==null && privateEndpoint==null].{id:id, name:name, rg:resourceGroup, location:location, tags:tags}" -o json
   ```
4. **Empty Network Security Groups (NSGs):**
   ```powershell
   az network nsg list --query "[?length(subnets || `[]`)==`0` && length(networkInterfaces || `[]`)==`0`].{id:id, name:name, rg:resourceGroup, location:location, tags:tags}" -o json
   ```
5. **Empty Resource Groups:**
   - List all RGs via `az group list -o json`, then check `az resource list --resource-group <rg> --query "length(@)" -o tsv` == `0`.

*(Alternative for scale: replace per-type CLI calls with `az graph query -q "..."` using Azure Resource Graph KQL.)*

### Step 5.4: Filtering Rules
A candidate is **excluded** (or marked `HasLock=true` and blocked from approval) if:
- Its Resource Group is in `settings.excludedResourceGroups`.
- Any tag matches `settings.excludedTags` (case-insensitive key/value).
- Any Azure Resource Lock covers its scope.
- `AgeDays < settings.minAgeDays` (when `timeCreated` is available).

---

## 6. Approval & Execution State Machine

![Resource Lifecycle State Machine](./docs/diagrams/03-resource-lifecycle-state.png)

```mermaid
stateDiagram-v2
    [*] --> EXTRACTED
    EXTRACTED --> PENDING : Written to CSV
    PENDING --> REJECTED : Reviewer sets REJECTED
    PENDING --> APPROVED : Reviewer sets APPROVED + Ticket
    APPROVED --> VALIDATING : Script 02 Pre-Flight
    VALIDATING --> SKIPPED : State changed / Lock found / Dry-Run
    VALIDATING --> DELETING : Live Mode & Checks Pass
    DELETING --> DELETED : az resource delete exit 0
    DELETING --> FAILED : Retries exhausted
    REJECTED --> [*]
    SKIPPED --> [*]
    DELETED --> [*]
    FAILED --> [*]
```

---

## 7. Deletion Logic (`02-delete-approved.ps1`)

### Step 7.1: Input Validation
- Require `-ManifestPath` (CSV) and `-Execute` switch (default is Dry-Run).
- Filter rows where `ApprovalStatus -eq "APPROVED"` and `ApprovedBy` and `ApprovalTicket` are non-empty.
- Enforce `count <= settings.maxDeleteBatchSize` to cap blast radius per run.

### Step 7.2: Pre-Flight Live Re-Verification (Per Resource)
Before deleting any resource, query live ARM state:
1. **Existence Check:** `az resource show --ids <ResourceId> -o json`
   - If not found (`ResourceNotFound`), log `ALREADY_DELETED` and continue.
2. **Lock Re-Check:** `az lock list --resource <ResourceId> -o json` (or scope prefix match).
   - If any lock exists, abort item with `BLOCKED_BY_LOCK`.
3. **Unused State Re-Check:**
   - For Disks: verify `properties.diskState -eq "Unattached"`.
   - For Public IPs: verify `properties.ipConfiguration -eq $null`.
   - For NICs: verify `properties.virtualMachine -eq $null`.
   - If attached since extraction, abort item with `STATE_CHANGED`.

### Step 7.3: Deletion Execution & Retry
```powershell
if (-not $Execute) {
    # Log SKIPPED_DRY_RUN to audit-<ts>.jsonl
    continue
}

# Retry loop (up to settings.retryCount) for transient 429/5xx errors
az resource delete --ids $row.ResourceId --verbose
```
- Capture `$LASTEXITCODE` and stderr.
- Write outcome (`DELETED` or `FAILED`) to `output/deletion-results-<ts>.csv` and `logs/audit-<ts>.jsonl`.

---

## 8. Sequence Diagram

![End-to-End Sequence](./docs/diagrams/02-end-to-end-sequence.png)

```mermaid
sequenceDiagram
    actor Operator
    participant Extract as 01-extract-unused.ps1
    participant AzCLI as Azure CLI (az login)
    participant ARM as Azure Resource Manager
    actor Approver
    participant Delete as 02-delete-approved.ps1

    Operator->>Extract: Run extraction
    Extract->>AzCLI: az account show
    AzCLI-->>Extract: Subscription & Tenant Context
    Extract->>ARM: Query disks, IPs, NICs, NSGs, locks
    ARM-->>Extract: Resource JSON payloads
    Extract-->>Operator: output/unused-resources-<ts>.csv

    Operator->>Approver: Share CSV for review
    Approver-->>Operator: Return CSV with APPROVED + Ticket

    Operator->>Delete: Run with -ManifestPath (Dry-Run)
    Delete->>ARM: Re-verify resource state & locks
    ARM-->>Delete: Current state OK
    Delete-->>Operator: Dry-Run Audit Log

    Operator->>Delete: Run with -Execute
    Delete->>ARM: az resource delete --ids <id>
    ARM-->>Delete: 200 OK / 202 Accepted
    Delete-->>Operator: deletion-results-<ts>.csv + audit-<ts>.jsonl
```
