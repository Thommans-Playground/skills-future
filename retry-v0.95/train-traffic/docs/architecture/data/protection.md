---
uid: 01a2ac40-fd30-7e3c-8e97-35fc8606b48a
type: architecture
context: protection
service: protection
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Protection: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/protection/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/protection.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `prt_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `prt_conflict` | `Conflict` | `id` | no | unknown (OPEN-007) | internal |
| `prt_movement_order` | `MovementOrder` | `id` | no | unknown (OPEN-007) | internal |

## Columns

### `prt_conflict`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `conflictId` | text | no | id | no |
| `trains` | text | no | two Train ids | no |
| `place` | text | no | TrackSection id | no |
| `predictedAt` | text | no | date-time | no |
| `timeToBraking` | text | no | seconds | no |
| `status` | text | no | one of the states of [Conflict](../../ontology/protection/conflict.md): `Warned`, `Intervened`, `Cleared` | no |
| `version` | integer | no | two edits at once | no |

### `prt_movement_order`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `orderId` | uuid | no | by identity, D3 | no |
| `trainId` | uuid | no | by identity, D3 | no |
| `kind` | text | no | slow, stop, hold, automatic stop | no |
| `speed` | text | no | mph, for slow | no |
| `givenBy` | text | no | dispatcher id or system | yes |
| `status` | text | no | one of the states of [MovementOrder](../../ontology/protection/movement-order.md): `Issued`, `InForce`, `Released` | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(train_id) WHERE status <> 'Released'` on orders of kind automatic stop | one automatic stop at a time per train | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
