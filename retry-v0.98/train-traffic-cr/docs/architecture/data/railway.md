---
uid: 01a2aff2-8e2d-738b-b813-8eb7cff5a501
type: architecture
context: railway
service: railway-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# railway: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/railway/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/railway-service.md) or an event. Diagram: [data model](diagrams/railway.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `rw_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `rw_region` | `Region` | `id` | no | tens (assumed) | internal |
| `rw_track_section` | `TrackSection` | `id` | no | thousands (assumed) | internal |
| `rw_train` | `Train` | `id` | no | hundreds (assumed) | internal |
| `rw_onboard_system` | `OnboardSystem` | `id` | no | thousands (assumed) | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `rw_track_section.region_id` | `rw_region` | foreign key | a section is part of its region |
| `rw_onboard_system.train_id` | `rw_train` | foreign key | a system is part of its train |

## Columns

### `rw_region`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `name` | text | no | unique | no |

### `rw_track_section`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `region_id` | uuid | no | FK to rw_region | no |
| `length_yards` | integer | no |  | no |
| `status` | text | no | one of the states of [TrackSection](../../ontology/railway/track-section.md): `available`, `unavailable` | no |

### `rw_train`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_number` | text | no | unique | no |
| `kind` | text | no | passenger or freight | no |
| `max_speed_mph` | integer | no | at most 250 (NFR-004) | no |

### `rw_onboard_system`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no | FK to rw_train | no |
| `kind` | text | no |  | no |

## Open questions

- OPEN-014: how long readings and records are kept
