# Azure Unused Resource Extraction & Approval-Based Deletion

Automates the discovery of unused/orphaned Azure resources using your local `az login` session, generates an auditable CSV approval manifest, and safely deletes only explicitly approved resources.

## Documentation & Diagrams
- [High-Level Design (HLD)](./HLD.md)
- [Low-Level Design (LLD)](./LLD.md)
- Diagrams (`docs/diagrams/`):
  - [01-high-level-architecture.png](./docs/diagrams/01-high-level-architecture.png) ([source](./docs/diagrams/01-high-level-architecture.mmd))
  - [02-end-to-end-sequence.png](./docs/diagrams/02-end-to-end-sequence.png) ([source](./docs/diagrams/02-end-to-end-sequence.mmd))
  - [03-resource-lifecycle-state.png](./docs/diagrams/03-resource-lifecycle-state.png) ([source](./docs/diagrams/03-resource-lifecycle-state.mmd))
  - [04-dependency-deletion-order.png](./docs/diagrams/04-dependency-deletion-order.png) ([source](./docs/diagrams/04-dependency-deletion-order.mmd))

## Prerequisites
- Azure CLI (`az >= 2.50.0`) logged in locally via `az login`
- Windows PowerShell 5.1+ or PowerShell 7+
- RBAC: `Reader` for extraction; `Contributor` (or scoped `*/delete`) for approved deletion

## Usage
1. Review and customize [config/settings.json](./config/settings.json) (`allowedSubscriptionIds`, `minAgeDays`, `excludedResourceGroups`, `excludedTags`).
2. Extract unused resources:
   ```powershell
   .\scripts\01-extract-unused.ps1
   ```
3. Review the generated CSV in `output/unused-resources-<timestamp>.csv`. For items to delete, set:
   - `ApprovalStatus` = `APPROVED`
   - `ApprovedBy` = `<approver-email>`
   - `ApprovalTicket` = `<change-ticket-id>`
4. Run a Dry-Run verification:
   ```powershell
   .\scripts\02-delete-approved.ps1 -ManifestPath .\output\unused-resources-<timestamp>.csv
   ```
5. Execute approved deletions:
   ```powershell
   .\scripts\02-delete-approved.ps1 -ManifestPath .\output\unused-resources-<timestamp>.csv -Execute
   ```
