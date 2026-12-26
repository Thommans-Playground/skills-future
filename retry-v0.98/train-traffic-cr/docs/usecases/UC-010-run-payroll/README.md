---
id: UC-010
uid: 01a2b00f-b386-7fe1-b3d7-57c34901ddcb
type: usecase
title: Run payroll
level: user-goal
actor: Payroll officer
secondary_actors: []
contexts: [payroll]
concepts: [PayRun, PayLine, PayPeriod, StaffMember, WorkSpell]
extends:
needs: [UC-009]
requirement: [REQ-017, REQ-018]
realises: [FR-024, FR-025, NFR-013]
status: draft
---

# UC-010: Run payroll

Added by [CR-001](../../changes/CR-001-payroll.md).

## Goal

Every two weeks, every staff member's pay for the pay period is worked out once, train crew from the hours they
actually worked with overtime, checked by a payroll officer and released.

**Trigger:** A pay period has ended and the payroll officer starts its pay run.

## Preconditions

- The payroll officer is signed in to the payroll console.
- Staff members and their pay terms are taken over from the old payroll machine (OPEN-024).

## Analysis

One pay run per period, each person once (RULE-017); crew overtime by RULE-016. Diagrams: [analysis class diagram](diagrams/uc-010-analysis-class.puml) · [robustness](diagrams/uc-010-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `startPayRun(period)` | 3 | the person is a payroll officer; the period has ended; no pay run of the period that is not discarded; no open spell in the period; every staff member has pay terms | a PayRun is `calculated` with one PayLine per staff member; crew lines carry normal and overtime hours (RULE-016); nobody is paid | AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-06, AC-010-07, AC-010-09 |
| `showPayRun(run)` | 4 | the person is a payroll officer | nothing changes; totals and lines returned | AC-010-01 |
| `releasePayRun(run)` | 6 | the run is `calculated` | the run is `released` and can no longer change | AC-010-05, AC-010-10 |
| `discardPayRun(run)` | 5a | the run is `calculated` | the run is `discarded`; the period can be run again | AC-010-08, AC-010-10 |

## Design

Placed in the payroll hexagon, behind the payroll console. Diagrams: [design sequence](diagrams/uc-010-design-sequence.puml) · [design class diagram](diagrams/uc-010-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive start, show, release and discard | RunPayrollService | application | controller | it is the use case |
| hold the lines, refuse a change after release | PayRun | domain | information expert | it knows its own state |
| work out a line: hours, overtime, pay (RULE-016) | PayCalculator | domain service | pure fabrication | the rule needs the person's terms and spells together; perhaps bought (OPEN-028) |
| one run per period, each person once (RULE-017) | PayRun, `payroll.Store` | domain, port | mechanism: keeping | a unique run per period in the store |
| keep runs, read staff and spells | `payroll.Store` | port | mechanism: keeping | decided once |
| check the person's role | RunPayrollService | application | mechanism: who may do what | decided once |
| report a refusal | RunPayrollService | application | mechanism: refusals | decided once |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1, 4, 5 the payroll screen | driving adapter | `payroll.PayRuns` | `api/payroll`, behind the payroll console |
| 2, 3, 6 check, work out, release | core | `payroll.Store` | `store/postgres` |

### Phases

| Phase | Who acts | Ends when |
|---|---|---|
| worked out | the system, in one batch | the run is `calculated` (within 1 hour, NFR-013) |
| checked | the payroll officer, as long as they need | released or discarded |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the pay period, for the batch: a unique run per period (RULE-017); spells of the period are read once, after checking none is open |
| What else runs at the same time? | UC-009: a crew member may sign on during the batch; a spell started after the period's end is not in it, and a spell of the period still open blocks the start (2b). Nothing in traffic runs here or waits for it (NFR-012, AC-010-11) |
| How consistent is it? | the run and all its lines are saved in one transaction |
| What if a part crashes mid-way? | nothing is saved; the officer starts again, and the Idempotency-Key makes a resent start count once |
| What does the actor see while waiting? | "Working out pay for 6,000 staff…" until the run is shown |
| What does it cost? | one batch every two weeks over about 35,000 spells and 6,000 lines |
| Pattern and decision | build or buy the PayCalculator (OPEN-028) |

## Main success scenario

1. The payroll officer starts the pay run for a pay period that has ended.
2. The system checks the period has ended, no pay run of it stands, none of its work spells is still open, and every staff member has pay terms.
3. The system works out each staff member's pay once: for train crew, the normal and overtime hours of their closed spells in the period and the pay for each (RULE-016); for other staff, by their pay terms (OPEN-023). Nobody is paid yet.
4. The system shows the pay run: the total, and each person's hours and pay.
5. The payroll officer checks it and releases it.
6. The system marks the pay run released; it can no longer change, and is ready to be paid (OPEN-022).

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-010-sequence.puml) · [state](diagrams/uc-010-state.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. start the pay run"] --> S2
  S2["2. check"] --> S3
  S3["3. work out each person's pay"] --> S4
  S4["4. show the run"] --> S5
  S5["5. check and release"] --> S6
  S6["6. released"]
  S1 -- "1a. not a payroll officer" --> E1a["refused"]
  S2 -- "2a. already run" --> E2a["refused"]
  S2 -- "2b. spells still open" --> E2b["refused, naming them"]
  S2 -- "2c. period not ended, or no pay terms" --> E2c["refused"]
  S5 -- "5a. a mistake found" --> E5a["discarded; run again"]
```

## Extensions

- **1a.** The person is not a payroll officer: the system refuses with "Only payroll officers can run payroll."
- **2a.** A pay run of the period stands, calculated or released: the system refuses with "Payroll for this period has already been run."
- **2b.** Work spells of the period are still open: the system refuses with "Close the open work spells first: C1, C7." (UC-009 *b).
- **2c.** The period has not ended, or a staff member has no pay terms: the system refuses with "This pay period has not ended yet." or "No pay terms for staff 10234."
- **5a.** The payroll officer finds a mistake: they discard the run, which can then be run again once the mistake is put right.

### At any step

- **\*a.** The start is sent twice: one pay run is made.
- **\*b.** Someone tries to release or discard a released run: the system refuses with "This pay run has already been released."

## Postconditions

- On success: one released pay run for the period, with one pay line for each staff member.
- On any failure before release: no pay run stands for the period, or the calculated one is unchanged.

## Business rules

- RULE-016: overtime beyond 8 hours a day or 40 a week, counted once
- RULE-017: one pay run per pay period, each person once

## Acceptance criteria

In [UC-010.feature](UC-010.feature).

## State

Moves a [PayRun](../../ontology/payroll/pay-run.md) from calculated to released or discarded: [state](diagrams/uc-010-state.puml).

## Open questions

- OPEN-021: overtime counted once; where a day and a week start
- OPEN-022: what happens after release
- OPEN-023: how other staff are paid
- OPEN-024: where staff and their pay terms come from
- OPEN-026: how long a pay run may take
- OPEN-028: build or buy the pay calculation

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Does the payroll officer check and release a pay run before anyone is paid? | yes | assumed: yes |
| 2026-12-26 | Can a calculated pay run be thrown away and run again? | yes, before release | assumed: yes, before release |
| 2026-12-26 | Can a released pay run be changed? | no: a correction is OPEN-022's | assumed: no |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-010 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-010? | yes | not asked: only the user can approve; left for them |
