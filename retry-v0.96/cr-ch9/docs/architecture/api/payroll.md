---
uid: 01a2add6-147e-7d79-98e0-11474c200f65
type: architecture
service: payroll
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: draft
---

# Payroll: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. Data: [data](../data/payroll.md). Added by [CR-001](../../changes/CR-001-payroll.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `signOn` | `payroll.Duty` | UC-015 step 1 | train crew member | the changed record | yes, with a request ID |
| `signOff` | `payroll.Duty` | UC-015 step 3 | train crew member, own duty | the changed record | yes, with a request ID |
| `correctDuty` | `payroll.Duty` | UC-015 5a | payroll clerk | the changed record | yes, with a request ID |
| `showDuties` | `payroll.Duty` | UC-015 step 5 | payroll clerk; train crew member, own duties | the changed record | yes |
| `flagOpenDuties` | `payroll.DutyWatch` | UC-015 3a | timer | the changed record | yes |
| `keepStaffMember` | `payroll.Staff` | UC-016 1a | payroll clerk | the changed record | yes, with a request ID |
| `startPayRun` | `payroll.PayRuns` | UC-016 step 1 | payroll clerk | the changed record | yes, with a request ID |
| `showPayRun` | `payroll.PayRuns` | UC-016 step 3 | payroll clerk | the changed record | yes |
| `releasePayRun` | `payroll.PayRuns` | UC-016 step 4 | payroll clerk | the changed record | yes, with a request ID |
| `addAdjustment` | `payroll.PayRuns` | UC-016 6b | payroll clerk | the changed record | yes, with a request ID |
| `bankConfirmed` | `payroll.BankInbox` | UC-016 step 6 | bank adapter | the changed record | yes, by pay run ID |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the duty is not theirs | "Only a payroll clerk corrects duties" / "Only a payroll clerk runs payroll" / "You may see only your own duties" | warn, with who and what | AC-015-08, AC-015-10, AC-016-10 |
| `staff-member.bad-state` | `Left`: sign on duty | "You are not on the payroll; ask the payroll office" | info | AC-015-08 |
| `crew-duty.already-on-duty` | `OnDuty`: sign on again | "You are already on duty since <time>" | info | AC-015-03 |
| `crew-duty.bad-state` | `SignedOff`, `Corrected`: edit or delete | "Duties cannot be changed; add a correction" | info | AC-015-07 |
| `pay-run.flagged-duties` | `Calculated`: release with flagged duties | "Settle the flagged duties first: <n> left" | info | AC-016-03 |
| `pay-run.already-released` | `Released`: start another run for the period | "Pay for this period is already released" | info | AC-016-06 |
| `pay-run.bad-state` | `Released`, `Paid`: change a payslip | "A released pay run cannot be changed; add an adjustment to the next pay run" | info | AC-016-09 |
| `payroll.unavailable` | the payroll service does not answer a crew terminal | "Duty sign-on is not available; tell your depot" | warn | AC-015-09 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `PayRunReleased` | `payroll` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
