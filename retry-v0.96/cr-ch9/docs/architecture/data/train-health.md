---
uid: 01a2ac40-fd30-7dad-8d0e-13f9dff27de1
type: architecture
context: train-health
service: train-health
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Train health: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/train-health/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/train-health.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `hlt_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `hlt_monitored_unit` | `MonitoredUnit` | `id` | no | unknown (OPEN-007) | internal |
| `hlt_maintenance_record` | `MaintenanceRecord` | `id` | yes | unknown (OPEN-007) | internal |

## Columns

### `hlt_monitored_unit`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `unitId` | uuid | no | by identity, D3 | no |
| `trainId` | uuid | no | by identity, D3 | no |
| `kind` | text | no | text | no |
| `safeRange` | text | no | range per sensor | no |
| `readRate` | text | no | per second | no |
| `status` | text | no | one of the states of [MonitoredUnit](../../ontology/train-health/monitored-unit.md): `Normal`, `AtRisk`, `Alarm` | no |
| `version` | integer | no | two edits at once | no |

### `hlt_maintenance_record`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `recordId` | uuid | no | by identity, D3 | no |
| `trainId` | uuid | no | by identity, D3 | no |
| `unitId` | uuid | no | by identity, D3 | no |
| `work` | text | no | text | no |
| `partsReplaced` | json | no | list | no |
| `by` | text | no | crew member | yes |
| `at` | text | no | date-time | no |
| `corrects` | text | yes | record id, optional | no |
| `status` | text | no | one of the states of [MaintenanceRecord](../../ontology/train-health/maintenance-record.md): `Recorded`, `Corrected` | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(record_id)` on records | a retried record adds no second row | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
