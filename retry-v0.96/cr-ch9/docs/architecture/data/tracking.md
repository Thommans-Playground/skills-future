---
uid: 01a2ac40-fd30-7cf9-98d5-88d3bc109245
type: architecture
context: tracking
service: tracking
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Tracking: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/tracking/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/tracking.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `trk_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `trk_train` | `Train` | `id` | no | unknown (OPEN-007) | internal |

## Columns

### `trk_train`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `trainId` | text | no | id | no |
| `consist` | json | no | list of vehicles | no |
| `maxSpeed` | text | no | mph | no |
| `brakingCurve` | text | no | braking distance by speed | no |
| `regionId` | uuid | no | by identity, D3 | no |
| `reporting` | text | no | one of the states of [Train](../../ontology/tracking/train.md): `Reporting`, `Degraded`, `Silent`, `Gone` | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(train_id)` | one latest position per train | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
