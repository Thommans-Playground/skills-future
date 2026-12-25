---
uid: 01a2add6-1484-7357-b2fa-c5987d9eca5d
type: architecture
context: payroll
service: payroll
database: not chosen (Choices still open on the hexagons page)
updated: 2026-12-25
status: draft
---

# Payroll: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/payroll/README.md); this
page says how they are stored. Only this context reads or writes these tables, in its own store in the office zone,
apart from every rail store (NFR-019). Diagram: [data model](diagrams/payroll.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `pay_` | the context can move with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id` | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | train IDs from tracking | contexts stay separable |
| D8 | The database holds the truth; the standby holds a synchronous copy. | replicated before acknowledging (RULE-014) | no accepted duty or pay run lost (NFR-023) |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, from the GPS-synchronised clock. | shown in local time | one time for every node |
| D12 | Bank accounts are encrypted at rest and shown masked. | `bankAccount` | NFR-021 |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `pay_staff_member` | `StaffMember` | `id` | no | about 6,000 kept (CTX-014) | personal, confidential |
| `pay_crew_duty` | `CrewDuty` | `id` | yes | about 55,000 (2,500 crew, about 22 duties each) | personal |
| `pay_pay_run` | `PayRun` | `id` | no | 2 to 3 | internal |
| `pay_payslip` | `Payslip`, with its `WorkedHours` as JSON | `id` | yes | about 13,000 | personal, confidential |

## Columns

### `pay_staff_member`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | yes |
| `staffId` | text | no | id | yes |
| `name` | text | no | text | yes |
| `trainCrew` | boolean | no | yes or no | no |
| `payBasis` | text | no | `hourly` or `salaried` | no |
| `rate` | numeric | no | money, to the cent | yes |
| `bankAccount` | bytes | no | encrypted, D12 | yes |
| `deductions` | json | no | list (OPEN-023) | yes |
| `status` | text | no | one of the states of [StaffMember](../../ontology/payroll/staff-member.md): `Active`, `Left` | no |
| `version` | integer | no | two edits at once | no |

### `pay_crew_duty`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `dutyId` | uuid | no | id | no |
| `staffId` | uuid | no | the staff member, foreign key | yes |
| `signedOnAt` | timestamp | no | date-time | yes |
| `signedOffAt` | timestamp | yes | date-time, optional | yes |
| `trainIds` | json | no | train IDs by identity, D3 | no |
| `flags` | json | no | `open-too-long`, `train-not-checked` | no |
| `corrects` | uuid | yes | the duty it corrects (RULE-017) | no |
| `reason` | text | yes | required for a correction | no |
| `status` | text | no | one of the states of [CrewDuty](../../ontology/payroll/crew-duty.md): `OnDuty`, `SignedOff`, `Corrected` | no |
| `version` | integer | no | two edits at once | no |

### `pay_pay_run`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `payRunId` | uuid | no | id; sent to the bank so a repeat pays once | no |
| `periodFirstDay` | date | no | PayPeriod | no |
| `periodLastDay` | date | no | PayPeriod | no |
| `calculatedAt` | timestamp | no | date-time | no |
| `releasedBy` | text | yes | payroll clerk | yes |
| `releasedAt` | timestamp | yes | date-time | no |
| `paidAt` | timestamp | yes | date-time | no |
| `status` | text | no | one of the states of [PayRun](../../ontology/payroll/pay-run.md): `Calculated`, `Discarded`, `Released`, `Paid` | no |
| `version` | integer | no | two edits at once | no |

### `pay_payslip`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `payRunId` | uuid | no | its pay run, foreign key | no |
| `staffId` | uuid | no | the staff member, foreign key | yes |
| `normalHours` | numeric | no | hours | yes |
| `overtimeHours` | numeric | no | hours (RULE-016) | yes |
| `workedHours` | json | no | WorkedHours per day and week | yes |
| `gross` | numeric | no | money, to the cent | yes |
| `deductions` | json | no | list of money | yes |
| `adjustments` | json | no | amount and the pay run it corrects (RULE-018) | yes |
| `net` | numeric | no | money, to the cent | yes |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(staff_id) WHERE status = 'OnDuty'` on duties | signing on twice | UC-015 1a |
| `UNIQUE(period_first_day) WHERE status IN ('Released','Paid')` on pay runs | two released runs for one period (RULE-018) | UC-016 1b |
| `UNIQUE(pay_run_id, staff_id)` on payslips | two payslips for one person in one run | UC-016 step 2 |

## Open questions

- OPEN-023: deductions, bank format
- OPEN-025: how long pay records are kept
