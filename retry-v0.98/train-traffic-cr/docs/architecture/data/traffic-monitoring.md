---
uid: 01a2aff2-8e2e-7f06-8144-242b20d71d25
type: architecture
context: traffic-monitoring
service: monitoring-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# traffic-monitoring: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/traffic-monitoring/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/monitoring-service.md) or an event. Diagram: [data model](diagrams/traffic-monitoring.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `tm_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `tm_alert` | `Alert` | `id` | no | thousands (assumed) | internal |
| `tm_deviation_tolerance` | `DeviationTolerance` | `region_id` | no | one per region | internal |
| `tm_region_picture` | none: technical | `train_id` | no | one row per train | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `tm_alert.train_id` | `rw_train in railway` | by identity, no constraint | railway owns trains |

## Columns

### `tm_alert`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `kind` | text | no | position lost, off plan, collision, out of range, likely failure | no |
| `train_id` | uuid | no | by identity | no |
| `region_id` | uuid | no | by identity; RULE-008 | no |
| `cause_id` | text | no | the event that raised it | no |
| `status` | text | no | one of the states of [Alert](../../ontology/traffic-monitoring/alert.md): `raised`, `cleared` | no |

### `tm_deviation_tolerance`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `region_id` | uuid | no | primary key | no |
| `distance_yards` | integer | no | OPEN-013 | no |
| `time_s` | integer | no | OPEN-013 | no |

### `tm_region_picture`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `train_id` | uuid | no | primary key | no |
| `region_id` | uuid | no |  | no |
| `position` | jsonb | yes |  | no |
| `route` | jsonb | yes |  | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(kind, cause_id) on tm_alert` | one event raising two alerts when it is delivered twice | FR-009 |

## Open questions

- OPEN-014: how long readings and records are kept
