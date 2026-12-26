---
uid: 01a2aff2-8e2f-732f-a44e-6cec93ff5016
type: architecture
context: train-tracking
service: tracking-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# train-tracking: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/train-tracking/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/tracking-service.md) or an event. Diagram: [data model](diagrams/train-tracking.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `tt_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `tt_tracked_train` | `TrackedTrain` | `train_id` | no | one per train | internal |
| `tt_position_fix` | `PositionFix` | `id` | yes | about 500 million (load.md, assumed) | internal |
| `tt_outbox` | none: technical | `id` | yes | as many as fixes | internal, kept 7 days |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `tt_position_fix.train_id` | `tt_tracked_train` | by identity, no constraint | history is kept even if a train leaves |

## Columns

### `tt_tracked_train`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `train_id` | uuid | no | primary key; by identity | no |
| `status` | text | no | one of the states of [TrackedTrain](../../ontology/train-tracking/tracked-train.md): `tracked`, `degraded`, `lost` | no |
| `last_fix` | jsonb | yes | the latest `PositionFix` | no |
| `reporting_interval_s` | numeric | no | OPEN-003 | no |

### `tt_position_fix`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no | by identity | no |
| `fix` | jsonb | no | position, speed, errors, sources | no |
| `at` | timestamptz | no |  | no |

### `tt_outbox`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | the event ID consumers deduplicate on | no |
| `payload` | jsonb | no |  | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(train_id, at) on tt_position_fix` | a reading counted twice | FR-007 |

## Open questions

- OPEN-014: how long readings and records are kept
