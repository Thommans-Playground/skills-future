---
uid: 01a2adcd-6824-7dce-9d30-34efd2d8e22a
type: architecture
context: operations
service: operations
database: not chosen (Choices still open in hexagons.md)
updated: 2026-12-25
status: draft
---

# Operations: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/operations/README.md); this page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/operations.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `ops_` | the context can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id`; satellite numbers and issue of data as separate unique columns | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | satellite, slot and site IDs held by identity | contexts stay separable |
| D8 | The store holds the truth, replicated to the standby centre. | NFR-018 | one place to back up and restore |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, with time zone. | system time offset kept apart (SystemTime) | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ops_alert` | `Alert` | `id` | no | unknown | internal |
| `ops_software_release` | `SoftwareRelease` | `id` | no | unknown | internal |
| `ops_audit_record` | `AuditRecord` | `id` | yes | unknown | internal |

## Columns

### `ops_alert`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `source` | event name | no | | no |
| `severity` | warning | critical | no | | no |
| `raised_at` | time | no | | no |
| `assigned_to` | person | no | | yes |
| `acknowledged_by` | person | yes | | yes |
| `status` | text | no | one of the states of [Alert](../../ontology/operations/alert.md): `Raised`, `Escalated`, `Acknowledged`, `Resolved` | no |

### `ops_software_release`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `target` | GroundEquipment kind or Satellite | no | | no |
| `version` | text | no | | no |
| `signature` | code | no | | no |
| `test_report` | link | no | | no |
| `prepared_by` | person | no | | yes |
| `approved_by` | person | yes | | yes |
| `previous` | version | yes | | no |
| `status` | text | no | one of the states of [SoftwareRelease](../../ontology/operations/software-release.md): `Received`, `Verified`, `Rejected`, `Approved`, `Installed`, `RolledBack` | no |

### `ops_audit_record`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `what` | text | no | | no |
| `who` | person or system | no | | no |
| `when` | time | no | | no |
| `why` | text | no | | no |

