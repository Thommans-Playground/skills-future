---
uid: 01a2b00f-b384-7a8d-bd08-9e6c5079c16a
type: architecture
context: payroll
service: payroll-service
database: Postgres (stack default; version not chosen), its own instance apart from traffic
updated: 2026-12-26
status: draft
---

# payroll: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/payroll/README.md); this page says how they are stored. Only this context reads or writes these tables, and no traffic context can reach them (NFR-012). Diagram: [data model](diagrams/payroll.puml). Added by [CR-001](../../changes/CR-001-payroll.md).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `py_` | The context can move out with its tables. |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | A row has its ID before it is saved, and logs can name it. |
| D5 | A unique constraint guards each step that may run twice. | see Guards | A resent sign-on or pay run cannot add a second row. |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | Who changed what (mechanism: history). |
| D11 | Time is UTC, with time zone. | | No daylight-saving gaps; the local day for RULE-016 is OPEN-021. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `py_staff_member` | `StaffMember` | `id` | no | about 6,000 in all (CTX-014) | confidential |
| `py_work_spell` | `WorkSpell` | `id` | no | about 75,000 (2,500 crew a day) | confidential |
| `py_pay_run` | `PayRun` | `id` | no | about 2 | confidential |
| `py_pay_line` | `PayLine` | `id` | yes | about 13,000 (6,000 every two weeks) | confidential |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `py_work_spell.staff_id` | `py_staff_member` | foreign key | a spell belongs to a known crew member |
| `py_pay_line.pay_run_id` | `py_pay_run` | foreign key | a line is part of its run |
| `py_pay_line.staff_id` | `py_staff_member` | foreign key | a line pays a known person |

## Columns

### `py_staff_member`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `staff_number` | text | no | unique | yes |
| `kind` | text | no | `train crew` or `other` | no |
| `normal_hourly_rate` | numeric | yes | above 0; required for train crew | yes |
| `pay_terms` | jsonb | yes | for other staff (OPEN-023) | yes |

### `py_work_spell`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `staff_id` | uuid | no | foreign key | yes |
| `status` | text | no | one of the [WorkSpell](../../ontology/payroll/work-spell.md) states: `open`, `closed` | no |
| `start_at` | timestamptz | no |  | yes |
| `end_at` | timestamptz | yes | after `start_at`; set when closed | yes |
| `closed_by` | text | yes | the crew member or the payroll officer | yes |

### `py_pay_run`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `period_first_day` | date | no | the PayPeriod | no |
| `status` | text | no | one of the [PayRun](../../ontology/payroll/pay-run.md) states: `calculated`, `released`, `discarded` | no |
| `started_by` | text | no | the payroll officer | yes |
| `released_by` | text | yes | the payroll officer | yes |

### `py_pay_line`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no |  | no |
| `pay_run_id` | uuid | no | foreign key | no |
| `staff_id` | uuid | no | foreign key | yes |
| `normal_hours` | numeric | yes | train crew: RULE-016 | yes |
| `overtime_hours` | numeric | yes | train crew: RULE-016 | yes |
| `pay` | numeric | no | gross | yes |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(staff_id) WHERE status = 'open' on py_work_spell` | a second open spell (signing on twice) | UC-009 2a |
| `UNIQUE(period_first_day) WHERE status <> 'discarded' on py_pay_run` | a second pay run for a period (RULE-017) | UC-010 2a |
| `UNIQUE(pay_run_id, staff_id) on py_pay_line` | paying a person twice in a run (RULE-017) | UC-010 step 3 |

## Open questions

- OPEN-022: how long pay records are kept, by payroll law
- OPEN-027: who may see pay and rates
