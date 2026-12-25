---
uid: 01a2ac40-fd30-778f-8ad0-8bae0022dca9
type: architecture
context: interchange
service: interchange
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Interchange: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/interchange/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/interchange.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `ixg_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ixg_train_handover` | `TrainHandover` | `id` | no | unknown (OPEN-007) | internal |

## Columns

### `ixg_train_handover`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `handoverId` | uuid | no | by identity, D3 | no |
| `trainId` | uuid | no | by identity, D3 | no |
| `direction` | text | no | outgoing or incoming | no |
| `boundaryPoint` | text | no | place | no |
| `expectedAt` | text | no | date-time | no |
| `status` | text | no | one of the states of [TrainHandover](../../ontology/interchange/train-handover.md): `Offered`, `Accepted`, `Refused`, `Completed` | no |
| `refusalReason` | text | yes | text, optional | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(train_id, boundary_point, expected_at)` | an offer received twice | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
