---
uid: 01a2abd3-8fef-74cc-92af-950afa91fde8
type: architecture
context: leave
service: vacation-tracking
database: not chosen (OPEN-013); a relational database with transactions
updated: 2026-12-25
status: draft
---

# Leave: data

How the leave context keeps its data. Words: [ontology](../../ontology/leave/README.md). Only this module reads or
writes these tables. Diagram: [data model](diagrams/leave.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `lv_` | the module can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | logs and e-mails can name a row before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | `employee_id`, `approver_id`, `rule_id` | contexts stay separable |
| D5 | A unique constraint guards each step that may run twice. | see Guards | a double submit or a redelivered event adds nothing |
| D6 | A finished record is written once and never updated. | `lv_balance_entry` | an award or adjustment cannot drift |
| D7 | A record that must not change when its inputs do keeps a copy of them. | `rule_breaches` JSON on the request | a later rule change never rewrites why a request was refused (RULE-009) |
| D9 | Deletion | none: nothing here is deleted; a request is kept at least seven years after its last day (NFR-014); beyond that OPEN-010 | the history window must be shown, and auditors look seven years back |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | all | who changed what, beside the activity log |
| D11 | Time is UTC, with time zone; leave days are dates. | | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `lv_leave_request` | `LeaveRequest` | `id` | no | unknown (OPEN-012) | personal; sick leave is health-related |
| `lv_leave_balance` | `LeaveBalance` | `id` | no | unknown | personal |
| `lv_balance_entry` | `BalanceEntry` | `id` | yes | unknown | personal |
| `lv_outbox` | none: technical | `id` | yes | unknown | internal, kept 7 days after sending |

LeavePeriod, ManagerDecision, Override and RuleBreach are columns or JSON on `lv_leave_request`.

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `lv_balance_entry.balance_id` | `lv_leave_balance` | foreign key | an entry cannot live without its balance |
| `lv_leave_request.employee_id`, `approver_id` | Employee in staff | by identity, no constraint | staff owns employees |
| `lv_leave_balance.employee_id` | Employee in staff | by identity | |

## Columns

### `lv_leave_request`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `employee_id` | uuid | no | by identity, D3 | yes, indirectly |
| `leave_type` | text | no | `vacation`, `sick`, `personal` | yes, for `sick` |
| `first_day`, `last_day` | date | no | `first_day <= last_day`; within RULE-003's window when submitted | no |
| `first_day_half`, `last_day_half` | text | no | `none`, `afternoon` / `none`, `morning` | no |
| `days` | numeric(5,1) | no | working days for the site, worked out at submit | no |
| `status` | text | no | one of the states of [LeaveRequest](../../ontology/leave/leave-request.md): `Pending`, `RuleRefused`, `Approved`, `Refused`, `Withdrawn`, `Cancelled` | no |
| `approver_id` | uuid | yes | set while `Pending` (RULE-004) | yes, indirectly |
| `rule_breaches` | json | yes | the RuleBreach copies, D7 | no |
| `decision_outcome`, `decision_by`, `decision_at`, `decision_comment` | text, uuid, timestamptz, text(500) | yes | set once (RULE-004) | comment may be |
| `override_by`, `override_role`, `override_reason`, `override_at` | uuid, text, text(500), timestamptz | yes | set once; reason at least 10 characters (RULE-005) | reason may be |
| `submitted_at` | timestamptz | no | | no |
| `submit_key` | uuid | no | sent by the page with each submit | no |
| `version` | integer | no | optimistic lock (mechanism: two edits at once) | no |

### `lv_leave_balance`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `employee_id` | uuid | no | by identity | yes, indirectly |
| `leave_type` | text | no | | no |
| `year` | integer | no | | no |
| `version` | integer | no | optimistic lock | no |

### `lv_balance_entry`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `balance_id` | uuid | no | foreign key | no |
| `kind` | text | no | `adjustment`, `award` | no |
| `days` | numeric(5,1) | no | an award is above zero; RULE-006 checked before saving | no |
| `reason` | text(500) | no | | may be |
| `by_id` | uuid | no | | yes, indirectly |

### `lv_outbox`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | the event ID | no |
| `event` | text | no | `leave-request.status-changed`, `employee.changed` | no |
| `payload` | json | no | the event's attributes | yes, indirectly |
| `sent_at` | timestamptz | yes | set once by the dispatcher | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(employee_id, submit_key)` on `lv_leave_request` | a double submit making two requests | UC-001 |
| `UNIQUE(employee_id, leave_type, year)` on `lv_leave_balance` | two balances for one year | UC-009 |
| `lv_outbox.id` primary key, `sent_at` set once | an e-mail sent twice for one event | UC-001, UC-002 |

## Indexes worth knowing

| Index | Serves |
|---|---|
| `lv_leave_request (employee_id, first_day)` | UC-004 and RULE-001, RULE-002 checks |
| `lv_leave_request (approver_id, status)` | UC-002 waiting list, UC-011 reminders |
| `lv_leave_request (first_day)` | UC-013 auditors' search by dates and by site (the site's employee IDs come from staff) |

## Open questions

- OPEN-010: how long requests are kept after seven years, and how long balances are kept
- OPEN-012: how many rows a month
