---
uid: 01a2ac40-fd30-7038-ad4e-cda2adde23b8
type: architecture
context: operations
service: operations
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: draft
---

# Operations: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/operations/README.md); this
page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/operations.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `ops_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train, section and region IDs from other contexts | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted change lost on failover |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | | one time for every node |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ops_node` | `Node` | `id` | no | unknown (OPEN-007) | internal |
| `ops_log_entry` | `LogEntry` | `id` | yes | unknown (OPEN-007) | internal |
| `ops_backup` | `Backup` | `id` | no | unknown (OPEN-007) | internal; the copies it names hold personal pay data (NFR-021), kept encrypted |

## Columns

### `ops_node`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `nodeId` | text | no | id | no |
| `capability` | text | no | name | no |
| `site` | text | no | place | no |
| `partner` | text | no | node id | no |
| `status` | text | no | one of the states of [Node](../../ontology/operations/node.md): `Active`, `Standby`, `Failed`, `OutOfService` | no |
| `version` | integer | no | two edits at once | no |

### `ops_log_entry`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `entryId` | uuid | no | by identity, D3 | no |
| `at` | text | no | date-time | no |
| `who` | text | no | person, role or system | yes |
| `what` | text | no | text | no |
| `subject` | text | no | the record it concerns | no |
| `version` | integer | no | two edits at once | no |

### `ops_backup`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `backupId` | text | no | id | no |
| `takenAt` | text | no | date-time | no |
| `covers` | json | no | list of stores, the payroll store among them (FR-053) | no |
| `restoredAt` | text | yes | date-time, optional | no |
| `version` | integer | no | two edits at once | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(entry_id)` on log entries | an entry retried is written once | |

## Open questions

- OPEN-007: how many rows: the size of the network is unknown
- OPEN-015: how long rows are kept
