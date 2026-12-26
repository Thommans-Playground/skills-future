---
uid: 01a2aff2-8e2d-73b1-b220-27f397f15588
type: architecture
context: routing
service: routing-service
database: Postgres (stack default; version not chosen)
updated: 2026-12-26
status: approved
---

# routing: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/routing/README.md); this page says how they are stored. Only this context reads or writes these tables: another one asks through the [API](../api/routing-service.md) or an event. Diagram: [data model](diagrams/routing.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `ro_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | see Links | Contexts stay separable. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A redelivered event cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ro_traffic_plan` | `TrafficPlan` | `id` | no | one per region per period | internal |
| `ro_planned_path` | `PlannedPath` | `id` | no | one per planned train | internal |
| `ro_route` | `Route` | `id` | no | one per train journey | internal |
| `ro_section_reservation` | `SectionReservation` | `section_id` | no | one per track section | internal |
| `ro_reservation_slot` | `SectionReservation` (its slots) | `id` | no | many per route | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `ro_planned_path.plan_id` | `ro_traffic_plan` | foreign key | a path is part of its plan |
| `ro_reservation_slot.section_id` | `ro_section_reservation` | foreign key | a slot is part of its section's reservation |
| `ro_route.train_id` | `rw_train in railway` | by identity, no constraint | railway owns trains |

## Columns

### `ro_traffic_plan`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `region_id` | uuid | no | by identity, D3 | no |
| `period_from` | timestamptz | no |  | no |
| `period_to` | timestamptz | no | after period_from | no |
| `status` | text | no | one of the states of [TrafficPlan](../../ontology/routing/traffic-plan.md): `draft`, `active`, `ended` | no |

### `ro_planned_path`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `plan_id` | uuid | no | FK to ro_traffic_plan | no |
| `train_id` | uuid | no | by identity, D3 | no |
| `steps` | jsonb | no | section and time, in order (`RouteStep` shape) | no |

### `ro_route`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `train_id` | uuid | no | by identity, D3 | no |
| `steps` | jsonb | no | `RouteStep` values, in order | no |
| `status` | text | no | one of the states of [Route](../../ontology/routing/route.md): `proposed`, `issued`, `completed`, `rejected`, `superseded` | no |
| `replaces` | uuid | yes | the route it supersedes | no |
| `approved_by` | text | yes | the dispatcher | yes |

### `ro_section_reservation`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `section_id` | uuid | no | primary key; by identity, D3 | no |
| `version` | integer | no | optimistic lock: one save per section at a time | no |

### `ro_reservation_slot`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `section_id` | uuid | no | FK to ro_section_reservation | no |
| `route_id` | uuid | no | by identity | no |
| `during` | tstzrange | no | no two overlap for one section: RULE-001 | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `EXCLUDE USING gist (section_id WITH =, during WITH &&) on ro_reservation_slot` | two trains holding one section at once (RULE-001) | FR-004 |

## Open questions

- OPEN-014: how long readings and records are kept
