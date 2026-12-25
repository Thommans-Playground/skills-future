---
id: UC-006
uid: 01a2abe0-33da-70c2-b6c9-e3149673fb1d
type: usecase
title: Award personal time
level: user-goal
actor: Manager
secondary_actors: [PortalSignOn]
contexts: [leave, leave-policy, staff, audit]
concepts: [LeaveBalance, BalanceEntry, LeavePolicy, LeaveRule, Employee, ActivityLogEntry]
extends:
needs: [UC-009]
requirement: [REQ-008, REQ-009]
realises: [FR-019, FR-021, NFR-007]
status: approved
---

# UC-006: Award personal time

## Goal

The manager has given an employee they approve for extra personal time, within the limit the policy sets, and it is
in the employee's balance at once.

**Trigger:** the manager wants to reward extra effort.

## Preconditions

- The manager is signed in and is the employee's approving manager.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `showAwardForm(employee)` | 1 | the manager approves for the employee | none: the employee's personal-time balance this year and how much more the manager may award them this year | AC-006-02 |
| `awardPersonalTime(employee, days, reason, awardKey)` | 3 | as above | a BalanceEntry of kind `award` is added to the employee's personal-time LeaveBalance for this year; an ActivityLogEntry is added | AC-006-01, AC-006-03, AC-006-04, AC-006-05, AC-006-06, AC-006-07 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-006-design-sequence.puml) ·
[design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the operations | `AwardPersonalTimeService` | application | controller | it is the use case |
| allow only the employee's approving manager, never on themselves | `AccessPolicy` | domain | mechanism: who may do what | RULE-006 |
| read the award limit | `leave.RulesCheck` | port | indirection | the limit is a LeaveRule of leave-policy |
| refuse an award over the limit, or not in half-day steps | `LeaveBalance.award(days, reason, by, limit, awardedSoFar)` | domain | information expert | the balance holds this year's awards |
| make the entry | `BalanceEntry` made by `LeaveBalance` | domain | creator | |
| keep the balance, refusing a stale version | `leave.LeaveBalances` | port | mechanism: two edits at once | HR may adjust at the same moment |
| refuse a double submit | `awardKey` | port | mechanism: two edits at once | |
| log it | `audit.ActivityLog` | port | mechanism: history | |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing held: the balance's version is checked on save |
| What else runs at the same time? | an HR adjustment of the same balance (UC-008): the version makes the later save look again; the employee submitting personal time (UC-001), which reads the balance: it sees the award only once committed; another award by the same manager in a second tab: the version stops both passing the limit together |
| How consistent is it? | one transaction: the balance, its entry and the log entry |
| What if a part crashes mid-way? | nothing is half saved; a retry with the same `awardKey` gives the first result |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | none |

## Main success scenario

1. The manager opens an employee they approve for and chooses "Award personal time". The system shows the employee's
   personal time left this year and how many more days the manager may award them this year.
2. The manager enters the days, in half-day steps, and a reason.
3. The manager submits.
4. The system adds the award to the employee's balance, logs it, and shows the new balance.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Award personal time"] --> S2["2. Days and reason"]
  S2 --> S3["3. Submit"]
  S3 --> S4["4. Added, logged, new balance"]
  S3 -- "3a. over the limit" --> E3a["Shows the limit; nothing added"]
  S2 -- "2a. wrong days or no reason" --> E2a["Message beside the field"]
  S1 -- "1a. no limit set" --> E1a["No award limit is set; ask HR"]
```

## Extensions

- **1a.** No award limit is set in the policy for the employee's site or the company (OPEN-004): the system shows "No
  award limit is set for <site>. Ask HR." and offers no award.
- **1b.** The manager does not approve for this employee, or it is themselves: "We could not find that employee."
- **2a.** The days are not above zero or not in half-day steps, or there is no reason: a message beside the field;
  nothing is added.
- **3a.** The award would take this year's awards to the employee above the limit: "This award would pass the limit of
  <n> days a year for this employee." and nothing is added.

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The same award is submitted twice: the second has no further effect.
- **\*c.** HR changed the balance a moment before: "This balance has just changed. Look again."

## Postconditions

- On success: one award entry on the employee's personal-time balance for this year, and one log entry.
- On any failure: the balance is as it was.

## Business rules

- RULE-006 Award within limits; RULE-008 Every change logged.
- This use case changes no lifecycle state (LeaveBalance has none), so it has no state diagram.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Open questions

- OPEN-004: the figures of the award limits

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-006; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Award in half-day steps? | yes | assumed, not asked: yes |
| 2026-12-25 | E-mail the employee about an award? | no: not asked for; it shows in My leave | assumed, not asked: no, left out |
| 2026-12-25 | Examples under REQ-008: an award of 1 day, an award past the limit? | adopt both | assumed, not asked: adopt, AC-006-01 and AC-006-03 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-006 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-006? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
