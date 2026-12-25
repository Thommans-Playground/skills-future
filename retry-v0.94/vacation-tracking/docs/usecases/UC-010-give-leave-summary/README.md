---
id: UC-010
uid: 01a2abe0-33e0-75c7-a6a3-6b2c631c0f95
type: usecase
title: Give a leave summary
level: user-goal
actor: InternalSystem
secondary_actors: []
contexts: [leave, leave-policy, staff]
concepts: [LeaveSummary, LeaveBalance, LeaveRequest, LeaveType, Employee, InternalSystem]
extends:
needs: [UC-001]
requirement: [REQ-010]
realises: [FR-025, NFR-005, NFR-013]
status: approved
---

# UC-010: Give a leave summary

## Goal

An authorised internal system has an employee's balance of each leave type and their approved leave, in one
documented shape, without seeing what it may not.

**Trigger:** another company system (payroll, planning; which ones is OPEN-009) needs an employee's leave.

## Preconditions

- The internal system is registered by a system administrator and presents its own service credential.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-010-analysis-class.puml) · [robustness](diagrams/uc-010-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `getLeaveSummary(employeeNumber, year)` | 1–2 | the caller's credential is valid and registered | none: a LeaveSummary with each leave type's days left in the year and the employee's `Approved` leave from the first day of the previous calendar year, sick leave shown as "absent" | AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-05, AC-010-06 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave), through the published contract of the
[vacation-tracking API](../../architecture/api/vacation-tracking.md). Diagrams: [design sequence](diagrams/uc-010-design-sequence.puml) ·
[design class diagram](diagrams/uc-010-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `getLeaveSummary` | `GiveLeaveSummaryService` | application | controller | it is the use case |
| know which system calls | the `summary-api` adapter's credential check | adapter | mechanism: sign-in | service credential per system |
| allow only registered systems | `AccessPolicy` | domain | mechanism: who may do what | |
| hide the type of sick leave | `LeaveSummary.forOutsideSystem()` | domain | information expert | NFR-013, decided in one place |
| work out days left | `BalanceCalculator` | domain | information expert | the same sum as UC-004 |
| find the employee by number | `leave.StaffDirectory` | port | indirection | |
| report a refusal in the contract's shape | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: a read |
| What else runs at the same time? | every write in leave; the summary is what is committed at the moment it reads. A request being decided shows only once approved |
| How consistent is it? | one read |
| What if a part crashes mid-way? | nothing changes; the caller asks again |
| What does the actor see while waiting? | an answer within 1 second for 95% of calls (NFR-005) |
| What does it cost? | one query per call; call rate unknown (OPEN-009, OPEN-012) |
| Pattern and decision | Open Host Service with a Published Language, because several systems read one contract; ADR for the framework waits on OPEN-013 |

## Main success scenario

1. The internal system asks for the leave summary of an employee, by employee number, for a year (this year if none).
2. The system answers with the employee's days left of each leave type in that year and their approved leave from
   the first day of the previous calendar year, each with its dates, days and leave type, sick leave shown as
   "absent".

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-010-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Ask for a summary"] --> S2["2. Balances and approved leave"]
  S1 -- "1a. no or bad credential" --> E1a["Unauthorised"]
  S1 -- "1b. unknown employee" --> E1b["Not found"]
  S1 -- "1c. year outside the window" --> E1c["Bad request"]
```

## Extensions

- **1a.** No credential, an unknown one, or one revoked: the system answers "unauthorised" and gives nothing.
- **1b.** No employee has that number: "not found".
- **1c.** The year is before last year or more than one year ahead: "bad request: year outside 2026 to 2028".
- **1d.** The employee is `Left`: the summary is given, marked "left on <date>".

### At any step

- **\*a.** The same call is repeated: the same answer, unless something changed meanwhile.

## Postconditions

- On success and on failure: nothing has changed.

## Business rules

- RULE-003 Request window (the same first day of the window).
- This use case changes no state, so it has no state diagram.

## Acceptance criteria

In [UC-010.feature](UC-010.feature).

## Open questions

- OPEN-009: which systems receive the summary, and whether they may see sick leave
- OPEN-012: call rate, for NFR-005's load test

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-010; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Show sick leave to other systems? | as "absent" only, until OPEN-009 answers | assumed, not asked: as "absent" |
| 2026-12-25 | Include waiting requests in the summary? | no, approved leave only (FR-025) | assumed, not asked: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-010 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-010? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
