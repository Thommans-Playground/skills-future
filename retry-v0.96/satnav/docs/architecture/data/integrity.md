---
uid: 01a2adcd-6823-743e-8fdf-2d67a512d37f
type: architecture
context: integrity
service: integrity
database: not chosen (Choices still open in hexagons.md)
updated: 2026-12-25
status: draft
---

# Integrity: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/integrity/README.md); this page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/integrity.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `int_` | the context can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id`; satellite numbers and issue of data as separate unique columns | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | satellite, slot and site IDs held by identity | contexts stay separable |
| D8 | The store holds the truth, replicated to the standby centre. | NFR-018 | one place to back up and restore |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, with time zone. | system time offset kept apart (SystemTime) | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `int_integrity_alert` | `IntegrityAlert` | `id` | no | unknown | internal |

## Columns

### `int_integrity_alert`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellite` | Satellite id | no | | no |
| `raised_at` | time | no | | no |
| `observed_error` | metres | no | | no |
| `threshold` | IntegrityThreshold | no | | no |
| `confirmed_by` | person | yes | | yes |
| `status` | text | no | one of the states of [IntegrityAlert](../../ontology/integrity/integrity-alert.md): `Raised`, `Broadcast`, `AwaitingConfirmation`, `Cleared` | no |

