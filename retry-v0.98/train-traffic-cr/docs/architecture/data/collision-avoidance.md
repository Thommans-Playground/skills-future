---
uid: 01a2aff2-8e2c-7197-afc5-eb2eb40a5143
type: architecture
context: collision-avoidance
service: collision-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# collision-avoidance: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/collision-avoidance/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/collision-service.md) or an event. Diagram: [data model](diagrams/collision-avoidance.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `ca_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ca_threatened_collision` | `ThreatenedCollision` | `id` | no | few (assumed) | internal |
| `ca_brake_command` | `BrakeCommand` | `id` | yes | few | internal |
| `ca_stop_order` | `StopOrder` | `id` | yes | few | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `ca_brake_command.collision_id` | `ca_threatened_collision` | foreign key | a command belongs to its collision |
| `ca_stop_order.collision_id` | `ca_threatened_collision` | foreign key | an order belongs to its collision |

## Columns

### `ca_threatened_collision`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_a` | uuid | no | by identity | no |
| `train_b` | uuid | no | by identity | no |
| `detected_at` | timestamptz | no |  | no |
| `status` | text | no | one of the states of [ThreatenedCollision](../../ontology/collision-avoidance/threatened-collision.md): `detected`, `braking`, `resolved` | no |

### `ca_brake_command`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `collision_id` | uuid | no | FK | no |
| `train_id` | uuid | no |  | no |
| `at` | timestamptz | no |  | no |

### `ca_stop_order`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `collision_id` | uuid | no | FK | no |
| `train_id` | uuid | no |  | no |
| `by` | text | no | the dispatcher | yes |
| `at` | timestamptz | no |  | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `partial UNIQUE(train_a, train_b) where status <> 'resolved'` | the same pair of trains detected twice | FR-012 |

## Open questions

- OPEN-014: how long readings and records are kept
