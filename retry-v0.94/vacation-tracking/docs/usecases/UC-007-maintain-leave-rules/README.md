---
id: UC-007
uid: 01a2abe0-33db-7e3b-af4b-fd9e556de6b3
type: usecase
title: Maintain the leave rules
level: user-goal
actor: HR clerk
secondary_actors: [PortalSignOn]
contexts: [leave-policy, audit]
concepts: [LeavePolicy, LeaveRule, LeaveType, Site, ActivityLogEntry]
extends:
needs: []
requirement: [REQ-006, REQ-009]
realises: [FR-020, FR-021, NFR-007]
status: approved
---

# UC-007: Maintain the leave rules

## Goal

The leave rules of the company or of one site say what HR has agreed, from the date HR chose, without a release.

**Trigger:** HR agrees a new entitlement, notice period, closed period or award limit, or a rule must end.

## Preconditions

- The HR clerk is signed in and holds that role (OPEN-007: who keeps the rules is unconfirmed).

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listRules(scope, state)` | 1 | the actor is an HR clerk | none: the rules of the company or a site, by kind, with their state and dates | AC-007-01 |
| `addRule(scope, kind, values, leaveType, inForceFrom, plainWords)` | 3 | as above | a LeaveRule is added to the scope's LeavePolicy (the policy is made if the site had none), `Scheduled` if its date is after today, `InForce` if today; an ActivityLogEntry is added | AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-09 |
| `changeRule(ruleId, values, inForceFrom, plainWords)` | 3a | the rule is `Scheduled` | its values, date or words are replaced; an ActivityLogEntry with before and after is added | AC-007-06, AC-007-07 |
| `retireRule(ruleId, retiredFrom)` | 3b | the rule is `Scheduled` or `InForce` | the rule is `Retired` from that date; an ActivityLogEntry is added | AC-007-08, AC-007-07 |
| `activateDueRules()` | timer | the day has begun | every `Scheduled` rule whose date is today or earlier is `InForce` | AC-007-10 |

## Design

In the [leave-policy hexagon](../../architecture/hexagons.md#leave-policy). Diagrams: [design sequence](diagrams/uc-007-design-sequence.puml) ·
[design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive list, add, change, retire | `MaintainRulesService` | application | controller | it is the use case |
| receive the daily activation | `ActivateRulesService` | application | controller | a timer drives it |
| allow only HR clerks | `AccessPolicy` | domain | mechanism: who may do what | NFR-007 |
| add a rule, refusing one that clashes with a rule of the same kind and leave type in force at the same time | `LeavePolicy.addRule(...)` | domain | creator, information expert | the policy holds all its rules |
| refuse a change of a rule in force or retired | `LeaveRule.change(...)`, `LeaveRule.retire(...)` | domain | information expert | it holds its state |
| check the values fit the kind | `RuleValues` per kind | domain | polymorphism | each kind knows its parameters |
| know today | `policy.Clock` | port | mechanism: the time | the in-force date decides the state |
| keep the policy, refusing a stale version | `policy.LeavePolicies` | port | mechanism: two edits at once | two clerks may edit one site |
| run the activation daily at 00:05 | the `scheduler` adapter | adapter | mechanism: timers | |
| log each change with before and after | `audit.ActivityLog` | port | mechanism: history | |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |
| give the rule its ID | `LeavePolicy` | domain | mechanism: ids | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing held: the policy's version is checked on save |
| What else runs at the same time? | employees submitting (UC-001), whose check reads the rules in force on the submit date: a rule added `InForce` today applies to submits that start after it commits (RULE-009); the 00:05 activation, which may run while a clerk edits the same policy: the version makes the later save look again; two clerks editing one site: the version lets one win |
| How consistent is it? | one transaction per policy |
| What if a part crashes mid-way? | nothing is half saved; the activation, run again, finds nothing more to do |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | Specification (each rule kind is a checkable condition), because new values must not need a release (FR-020) |

## Main success scenario

1. The HR clerk opens "Leave rules" and chooses the company or a site. The system lists its rules by kind, with
   their state and dates.
2. The HR clerk chooses "Add a rule".
3. The HR clerk picks a kind, a leave type or all, the values, the date it is in force from, and the words shown to an
   employee when it refuses, and saves.
4. The system adds the rule, `Scheduled` for a later date or `InForce` for today, logs it, and lists it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[LeaveRule lifecycle](../../ontology/leave-policy/diagrams/leave-rule-states.puml) ·
[this use case's state view](diagrams/uc-007-state.puml)

```mermaid
flowchart TD
  S1["1. Leave rules for a scope"] --> S2["2. Add a rule"]
  S2 --> S3["3. Kind, values, date, words"]
  S3 --> S4["4. Scheduled or InForce, logged"]
  S3 -- "3a. change a scheduled rule" --> E3a["Changed, logged"]
  S3 -- "3b. retire a rule" --> E3b["Retired, logged"]
  S3 -- "3c. clashes with a rule" --> E3c["Shows the clashing rule"]
  S3 -- "3d. date in the past" --> E3d["Refused"]
```

## Extensions

- **3a.** The HR clerk changes a `Scheduled` rule: the system saves the new values and logs before and after. A rule
  `InForce` cannot be changed: "A rule in force cannot be changed. Retire it and add a new one from the date you
  want."
- **3b.** The HR clerk retires a rule from a date, today or later: it is `Retired` from that date and logged. A
  `Retired` rule: "This rule is retired."
- **3c.** Another rule of the same kind and leave type for the same scope is in force on any of the same days: "This
  clashes with <rule>, in force from <date>. Retire it first, from the day before." Nothing is saved.
- **3d.** The in-force date is before today: "A rule cannot start in the past."; nothing is saved.
- **3e.** The values do not fit the kind (a negative number of days, a closed period ending before it starts) or the
  words are empty: a message beside the field.

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The actor is not an HR clerk: "You cannot do this."
- **\*c.** Another clerk saved this policy a moment before: "These rules have just changed. Look again."
- **\*d.** (timer) At 00:05 every day the system moves each `Scheduled` rule whose date has come to `InForce`.

## Postconditions

- On success: the policy holds the rule in its new state; one log entry per change.
- On any failure: the policy is as it was.

## Business rules

- RULE-009 Rules in force on the day of submission; RULE-008 Every change logged.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Open questions

- OPEN-007: who keeps the leave rules
- OPEN-004: the figures of the award limits

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-007; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | May a rule in force be changed in place? | no: retire it and add a new one, so old refusals stay explainable | assumed, not asked: no |
| 2026-12-25 | May a rule start in the past? | no | assumed, not asked: no |
| 2026-12-25 | Who keeps the rules? | HR clerks, until OPEN-007 says otherwise | assumed, not asked: HR clerks |
| 2026-12-25 | Find by what you set: list rules by scope and state? | yes | assumed, not asked: yes, AC-007-01 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-007 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-007? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
