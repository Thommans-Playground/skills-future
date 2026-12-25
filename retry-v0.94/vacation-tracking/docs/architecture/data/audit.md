---
uid: 01a2abd3-8fee-7252-8c3e-e12ecc2d0710
type: architecture
context: audit
service: vacation-tracking
database: not chosen (OPEN-013)
updated: 2026-12-25
status: approved
---

# Audit: data

How the activity log is kept. Words: [ontology](../../ontology/audit/README.md). Diagram:
[data model](diagrams/audit.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | `au_` | |
| D6 | A finished record is written once and never updated. | every row; the application's database user may only insert and select | RULE-008, NFR-008 |
| D9 | Deletion | none through the application; retention is OPEN-010 | |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `au_activity_log_entry` | `ActivityLogEntry` | `id` | yes | unknown (OPEN-012) | personal, audit |

## Columns

### `au_activity_log_entry`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `at` | timestamptz | no | | no |
| `actor_id` | uuid | yes | null for the HR feed or a timer | yes, indirectly |
| `actor_kind` | text | no | `person`, `hr-feed`, `timer` | no |
| `role` | text | no | | no |
| `action` | text | no | such as `leave-request.submit`, `balance.adjust` | no |
| `record_kind`, `record_id` | text, uuid | no | | no |
| `subject_employee_id` | uuid | yes | whose leave it concerns, for search | yes, indirectly |
| `before`, `after` | json | yes | | yes |
| `reason` | text | yes | | may be |

## Indexes worth knowing

| Index | Serves |
|---|---|
| `au_activity_log_entry (subject_employee_id, at)` | UC-012 search by employee and dates |
| `au_activity_log_entry (record_id)` | UC-012 search by request |
