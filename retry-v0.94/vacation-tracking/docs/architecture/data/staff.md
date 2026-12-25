---
uid: 01a2abd3-8fef-730d-b35b-3fdfa7f7448d
type: architecture
context: staff
service: vacation-tracking
database: not chosen (OPEN-013)
updated: 2026-12-25
status: approved
---

# Staff: data

How the staff context keeps employees. Words: [ontology](../../ontology/staff/README.md). Diagram:
[data model](diagrams/staff.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `st_` | |
| D2 | Keys are made by the application; the business code is separate. | UUID v7 `id`; `hr_number` from HR, unique | HR numbers may be reused by the legacy systems (unknown) |
| D4 | An outside answer is kept whole in JSON; what our rules read gets a typed column. | `st_feed_record.raw` | the legacy format can change without a migration |
| D5 | A unique constraint guards each step that may run twice. | see Guards | a feed run repeated adds nothing |
| D9 | Deletion | none: a leaver is `Left`; retention is OPEN-010 | |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | all | |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `st_employee` | `Employee` | `id` | no | unknown (OPEN-012) | personal |
| `st_feed_run` | none: technical | `id` | yes | about 22 | internal |
| `st_feed_record` | none: technical, a received legacy record | `id` | yes | unknown | personal, kept 30 days (assumed) |
| `st_outbox` | none: technical | `id` | yes | unknown | internal, kept 7 days |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `st_employee.approving_manager_id` | `st_employee` | foreign key | a manager is an employee of the same context |
| `st_feed_record.run_id` | `st_feed_run` | foreign key | |

## Columns

### `st_employee`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `hr_number` | text | no | unique | yes |
| `name`, `email` | text | no | | yes |
| `site_code`, `site_name` | text | no | | no |
| `approving_manager_id` | uuid | yes | foreign key to `st_employee` | yes, indirectly |
| `needs_approval` | boolean | no | default true (FR-017) | no |
| `roles` | text[] | no | `hr-clerk`, `system-administrator` | no |
| `status` | text | no | one of the states of [Employee](../../ontology/staff/employee.md): `Active`, `Left` | no |
| `version` | integer | no | optimistic lock | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(run_date)` on `st_feed_run` | a night's feed taken in twice | UC-009 |
| `UNIQUE(hr_number)` on `st_employee` | a joiner added twice | UC-009 |
