---
uid: 01a2aff2-8e2e-721b-acc8-b7e1f41720d0
type: architecture
context: train-health
service: health-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# train-health: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/train-health/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/health-service.md) or an event. Diagram: [data model](diagrams/train-health.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `th_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `th_onboard_reading` | `OnboardReading` | `id` | yes | about 5 billion (load.md, assumed) | internal |
| `th_normal_range` | `NormalRange` | `system_id` | no | one per onboard system | internal |
| `th_failure_prediction` | `FailurePrediction` | `id` | no | one per system per route | internal |
| `th_failure_threshold` | `FailureThreshold` | `system_kind` | no | one per system kind | internal |
| `th_maintenance_record` | `MaintenanceRecord` | `id` | yes | hundreds (assumed) | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `th_onboard_reading.system_id` | `rw_onboard_system in railway` | by identity, no constraint | railway owns onboard systems |
| `th_maintenance_record.corrects` | `th_maintenance_record` | foreign key | a correction names a real record |

## Columns

### `th_onboard_reading`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no | by identity | no |
| `system_id` | uuid | no | by identity | no |
| `value` | numeric | no |  | no |
| `at` | timestamptz | no |  | no |

### `th_normal_range`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `system_id` | uuid | no | primary key | no |
| `low` | numeric | no |  | no |
| `high` | numeric | no | above low | no |

### `th_failure_prediction`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no |  | no |
| `system_id` | uuid | no |  | no |
| `route_id` | uuid | no | by identity | no |
| `likelihood` | numeric | no | 0 to 1 | no |
| `at` | timestamptz | no |  | no |

### `th_failure_threshold`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `system_kind` | text | no | primary key | no |
| `likelihood` | numeric | no | 0 to 1 | no |

### `th_maintenance_record`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no | by identity | no |
| `system_id` | uuid | no | by identity | no |
| `work` | text | no |  | no |
| `by` | text | no | the maintenance engineer | yes |
| `at` | timestamptz | no |  | no |
| `corrects` | uuid | yes | the record it corrects: RULE-015 | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(train_id, system_id, at) on th_onboard_reading` | a reading delivered twice | FR-016 |
| `no UPDATE or DELETE grant on th_maintenance_record` | a record being changed (RULE-015) | FR-021 |

## Open questions

- OPEN-014: how long readings and records are kept
