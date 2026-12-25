---
uid: 01a2ac40-fd30-7f3a-b9d0-f31bac674949
type: architecture
context: planning
service: planning
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Planning: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/planning/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/planning.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `pln_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `pln_traffic_plan` | `TrafficPlan` | `id` | no | unknown (OPEN-007) | internal |
| `pln_train_route` | `TrainRoute` | `id` | no | unknown (OPEN-007) | internal |
| `pln_planned_service` | `PlannedService` | `id` | no | unknown (OPEN-007) | internal |

## Columns

### `pln_traffic_plan`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `planId` | uuid | no | by identity, D3 | no |
| `regionId` | uuid | no | by identity, D3 | no |
| `periodStart` | text | no | date-time | no |
| `periodEnd` | text | no | date-time | no |
| `status` | text | no | one of the states of [TrafficPlan](../../ontology/planning/traffic-plan.md): `Draft`, `Checked`, `Published`, `Withdrawn` | no |
| `copiedFrom` | text | yes | plan id, optional | no |
| `version` | integer | no | two edits at once | no |

### `pln_train_route`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `routeId` | uuid | no | by identity, D3 | no |
| `trainId` | uuid | no | by identity, D3 | no |
| `serviceId` | uuid | yes | by identity, D3 | no |
| `sections` | json | no | list of RouteSection | no |
| `status` | text | no | one of the states of [TrainRoute](../../ontology/planning/train-route.md): `Proposed`, `Issued`, `Active`, `Completed`, `Cancelled`, `Replaced` | no |
| `version` | text | no | number | no |
| `version` | integer | no | two edits at once | no |

### `pln_planned_service`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `serviceId` | uuid | no | by identity, D3 | no |
| `origin` | text | no | place | no |
| `destination` | text | no | place | no |
| `stops` | json | no | list of place and time | no |
| `sectionsClaimed` | json | no | list of section id and time window | no |
| `traffic_plan_id` | uuid | no | foreign key to its root | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(route_id, version)` | a route change saved twice | |
| `UNIQUE(plan_id, service_id)` | one planned service once in a plan | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
