---
id: UC-015
uid: 01a2add9-894f-7fb8-a67f-f92724cb844e
type: usecase
title: Record a crew duty
level: user-goal
actor: Train crew member
secondary_actors: [Payroll clerk]
contexts: [payroll, tracking]
concepts: [CrewDuty, StaffMember, Train]
extends:
needs: []
requirement: [REQ-015]
realises: [FR-045, FR-046, FR-048, NFR-019, NFR-021]
status: draft
---

# UC-015: Record a crew duty

## Goal

A train crew member's time on duty is on record, from signing on to signing off, with the trains they crewed, never
altered, and correctable by a payroll clerk with a reason. It is the source of their hours (UC-016), in place of the
planned crews the change request assumed the system knew (OPEN-020). Added by [CR-001](../../changes/CR-001-payroll.md).

**Trigger:** A train crew member starts or ends a duty at a depot or station; or a payroll clerk finds a duty wrong or
missing.

## Preconditions

- The crew member is signed in at a crew terminal with the crew role, and is `Active` on the payroll.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is
kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-015-analysis-class.puml) · [robustness](diagrams/uc-015-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `signOn(staffId, trainIds)` | 1-2 | the caller is train crew, `Active`, with no duty `OnDuty` | an `OnDuty` duty kept with the time; flagged `train-not-checked` for a train tracking did not confirm in time | AC-015-01, AC-015-03, AC-015-04 |
| `signOff(dutyId)` | 3-4 | the duty is theirs and `OnDuty` | the duty `SignedOff` with the time; hours shown | AC-015-02 |
| `flagOpenDuties()` | 3a | timer | each duty `OnDuty` past the limit is flagged `open-too-long` | AC-015-05 |
| `showDuties(staffId, period)` | 5 | the caller is a payroll clerk, or the crew member themselves | none: a query | AC-015-10 |
| `correctDuty(dutyId?, times, trainIds, reason)` | 5a | the caller is a payroll clerk; a reason is given | a new duty kept; the duty it names, if any, `Corrected` and kept as it was | AC-015-06 |

## Design

The classes that do the work, each in the core, a port or an adapter of the payroll hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-015-design-sequence.puml) · [design class diagram](diagrams/uc-015-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive sign-on, sign-off, corrections and queries | DutyService | application | controller | it is the use case |
| open, close and correct a duty | CrewDuty | domain | creator | a duty makes its correction (RULE-017) |
| refuse a second open duty | CrewDuty | domain | information expert | it knows its state |
| check a named train is known, without waiting | `tracking.Positions` via `tracking-client` | port | customer-supplier | NFR-019: short timeout, rate limit, flag on no answer |
| keep duties | `payroll.DutyStore` | port | mechanism: keeping | decided once |
| read the crew member's payroll state | `payroll.StaffStore` | port | mechanism: keeping | decided once |
| log every sign-on, sign-off, correction and view | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | DutyService | application | mechanism: refusals | decided once |
| know the time | `Clock` | port | mechanism: the time | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 sign on | core | `payroll.Duty`, `tracking.Positions`, `payroll.DutyStore` | `console/crew`, `tracking-client`, `store` |
| 3-4 sign off | core | `payroll.Duty`, `payroll.DutyStore` | `console/crew`, `store` |
| 3a flag | core | `payroll.DutyWatch`, `payroll.DutyStore` | `timer`, `store` |
| 5, 5a show and correct | core | `payroll.Duty`, `payroll.DutyStore`, `operations.Log` | `console/payroll`, `store`, `log-client` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing: duties are only added; the one-open-duty guard is a unique constraint. |
| What else runs at the same time? | Many crew sign on at shift change at once: each duty is its own row. A pay run (UC-016) reads duties while new ones land: it reads only duties of its ended period, and a correction made after it is calculated sends it back to recalculate (UC-016 3a). The timer (3a) may flag a duty while its crew member signs off: the sign-off wins and the flag is dropped in the same transaction. Every rail use case runs meanwhile, and none waits on this one: tracking answers `isTrainKnown` or the call times out (NFR-019). |
| How consistent is it? | One transaction per duty, or per correction and the duty it corrects. |
| What if a part crashes mid-way? | The duty is kept or not; never half. A crew terminal that gets no answer shows *b. |
| What does the actor see while waiting? | "On duty since 06:10" within 1 s (NFR-014). |
| What does it cost? | About 5,000 sign-ons and sign-offs a day; up to 10 calls a second to tracking at shift change, capped. |
| Pattern and decision | Append-only duties (RULE-017); a timeout and rate limit on the one call out (P7). |

## Main success scenario

1. The crew member signs on duty at a crew terminal, naming the trains they will crew.
2. The system checks with tracking that each train is known, keeps the duty as OnDuty with the time, and shows "On duty since 06:10".
3. At the end of the duty, the crew member signs off.
4. The system keeps the duty as SignedOff with the time and shows the hours on duty: "Off duty: 9 h 20 min".
5. The crew member, or a payroll clerk, sees the crew member's duties for the pay period.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-015-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [CrewDuty lifecycle](../../ontology/payroll/diagrams/crew-duty-states.puml) · [this use case's view of CrewDuty](diagrams/uc-015-state.puml)

```mermaid
flowchart TD
  S1["1. Sign on, naming trains"] --> S2
  S2["2. Trains checked; OnDuty"] --> S3
  S3["3. Sign off"] --> S4
  S4["4. SignedOff; hours shown"] --> S5
  S5["5. Duties for the period"]
  S1 -- "1a. already on duty" --> E1a["refused: already on duty since …"]
  S2 -- "2a. train not confirmed" --> E2a["kept, flagged: train not checked"]
  S3 -- "3a. not signed off in time" --> E3a["flagged for the payroll clerk"]
  S5 -- "5a. clerk corrects or adds" --> E5a["new duty with a reason; old one Corrected"]
  S5 -- "5b. edit or delete" --> E5b["refused: add a correction"]
  S5 -- "5c. another's duties" --> E5c["refused: only your own"]
```

## Extensions

- **1a.** The crew member already has a duty OnDuty: the system refuses: "You are already on duty since 06:10"; nothing is kept.
- **2a.** Tracking does not know a named train, or does not answer within its timeout: the system keeps the duty as OnDuty, flagged "train not checked" for the payroll clerk, and answers the crew member as in step 2; tracking is never made to wait (NFR-019).
- **3a.** The crew member has not signed off within the set limit (14 hours, assumed): the timer flags the duty "open too long" for the payroll clerk; it stays OnDuty until it is signed off or corrected.
- **5a.** A payroll clerk corrects a duty's times or trains, or adds a duty that was never signed: they give the times, the trains and a reason; the system keeps the correction as a new duty and marks the duty it names Corrected, kept as it was and shown struck through beside its correction; the flags of the corrected duty are settled.
- **5b.** Anyone tries to edit or delete a duty: the system refuses: "Duties cannot be changed; add a correction".
- **5c.** A crew member asks for another crew member's duties: the system refuses: "You may see only your own duties".

### At any step

- **\*a.** Someone without the needed role tries a step: refused, and logged: a sign-on by someone not train crew, "Only train crew sign on duty"; a sign-on by someone who has left the payroll, "You are not on the payroll; ask the payroll office"; a correction by someone not a payroll clerk, "Only a payroll clerk corrects duties".
- **\*b.** The payroll service does not answer the crew terminal: the terminal shows "Duty sign-on is not available; tell your depot"; the crew member goes to work as rostered, trains run as normal, and a payroll clerk adds the duty later (5a).
- **\*c.** Every sign-on, sign-off, correction and view of duties is logged with who and when (NFR-018, NFR-021).

## Postconditions

- On success: the duty is kept, never changed, with its times and trains; flags tell the payroll clerk what to check.
- On any failure: nothing is kept; earlier duties are unchanged; no train and no safety function is affected.

## Business rules

- RULE-017: crew duties are only added, never changed.

## Acceptance criteria

In [UC-015.feature](UC-015.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A crew member forgets to sign off: the duty is flagged | REQ-015 | adopted | AC-015-05 |

## Open questions

- OPEN-020: crews planned for trains are not known; is duty sign-on enough, or should the engineer's duty come from the cab sign-on
- OPEN-021: which day a duty crossing midnight belongs to

## Asked

No one could be asked in this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Where do crew sign on: a crew terminal, or the cab? | a crew terminal at depots and stations, for every crew role | assumed, not asked → OPEN-020 |
| 2026-12-25 | What happens to a sign-on when tracking does not answer? | keep it, flagged; never wait | assumed, not asked |
| 2026-12-25 | What happens when payroll is down at sign-on? | the crew works as rostered; the clerk adds the duty later | assumed, not asked |
| 2026-12-25 | Life check: can a duty be removed? | out: RULE-017 | assumed, not asked: life_out [remove] on CrewDuty |
| 2026-12-25 | Find by what you set: can duties be found by train? | not now: by crew member and pay period | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-015 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-015? | yes | not asked: left as draft |
