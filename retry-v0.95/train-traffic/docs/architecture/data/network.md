---
uid: 01a2ac40-fd30-7097-8856-969a955da3fa
type: architecture
context: network
service: network
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: approved
---

# Network: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/network/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/network.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `net_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `net_region` | `Region` | `id` | no | unknown (OPEN-007) | internal |
| `net_track_section` | `TrackSection` | `id` | no | unknown (OPEN-007) | internal |

## Columns

### `net_region`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `regionId` | text | no | id | no |
| `name` | text | no | text | no |
| `controller` | text | no | dispatcher id | yes |
| `offeredTo` | text | yes | dispatcher id, optional | no |
| `latenessMargin` | text | no | minutes | no |
| `status` | text | no | one of the states of [Region](../../ontology/network/region.md): `Controlled`, `HandoverOffered` | no |
| `version` | integer | no | two edits at once | no |

### `net_track_section`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `sectionId` | uuid | no | by identity, D3 | no |
| `regionId` | uuid | no | by identity, D3 | no |
| `length` | text | no | yards | no |
| `speedLimit` | text | no | mph | no |
| `status` | text | no | one of the states of [TrackSection](../../ontology/network/track-section.md): `InService`, `OutOfService` | no |
| `closedReason` | text | yes | text, optional | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(region_id)` on the controller | one controller per region (RULE-004) | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
