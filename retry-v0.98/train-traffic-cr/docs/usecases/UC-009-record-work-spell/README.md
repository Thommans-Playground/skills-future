---
id: UC-009
uid: 01a2b00f-b386-7ce6-9e09-4de2e9d8ce5b
type: usecase
title: Record work spell
level: user-goal
actor: Train crew member
secondary_actors: [Payroll officer]
contexts: [payroll]
concepts: [WorkSpell, StaffMember]
extends:
needs: []
requirement: [REQ-018]
realises: [FR-023]
status: draft
---

# UC-009: Record work spell

Added by [CR-001](../../changes/CR-001-payroll.md).

## Goal

Each spell a train crew member actually works is recorded from their signing on to their signing off, so their pay can
be worked out from it (UC-010) instead of from a paper timesheet.

**Trigger:** A train crew member starts or ends their work.

## Preconditions

- The crew member is a staff member of kind train crew and is signed in to the payroll console or a sign-on point
  (where: OPEN-020).

## Analysis

A crew member has at most one open spell; a spell closes once. Diagrams: [analysis class diagram](diagrams/uc-009-analysis-class.puml) · [robustness](diagrams/uc-009-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `signOn()` | 2 | the person is train crew; they have no open spell | a WorkSpell is `open`, starting now | AC-009-01, AC-009-04, AC-009-05 |
| `signOff()` | 5 | they have an open spell | the spell is `closed`, ending now; its hours are returned | AC-009-02, AC-009-05 |
| `closeSpell(spell, end)` | *b | the person is a payroll officer; the spell is `open`; end after start | the spell is `closed` at that end, noted as closed by the payroll officer | AC-009-03 |

## Design

Placed in the payroll hexagon, behind the payroll console. Diagrams: [design sequence](diagrams/uc-009-design-sequence.puml) · [design class diagram](diagrams/uc-009-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive sign-on, sign-off and close | RecordWorkSpellService | application | controller | it is the use case |
| open and close a spell, refuse a second open one | WorkSpell | domain | information expert | it knows its own state |
| read the time | `payroll.Clock` | port | mechanism: time | decided once |
| keep spells | `payroll.Store` | port | mechanism: keeping | decided once |
| check the person's role and that the spell is theirs | RecordWorkSpellService | application | mechanism: who may do what | decided once |
| report a refusal | RecordWorkSpellService | application | mechanism: refusals | decided once |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1, 4 the sign-on screen | driving adapter | `payroll.WorkSpells` | `api/payroll`, behind the payroll console |
| 2, 5 open and close | core | `payroll.Store`, `payroll.Clock` | `store/postgres`, `clock/system` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the crew member's open spell, for one save; a unique open spell per person guards a race |
| What else runs at the same time? | UC-010 may start while a spell of the period is still open: it refuses until the spell is closed (UC-010 2b); no traffic use case touches payroll |
| How consistent is it? | one save per spell |
| What if a part crashes mid-way? | an Idempotency-Key makes a resent sign-on or sign-off count once |
| What does the actor see while waiting? | the time they pressed, until it is confirmed |
| What does it cost? | about 5,000 saves a day (2,500 crew, twice each) |
| Pattern and decision | none |

## Main success scenario

1. The train crew member signs on at the start of their work.
2. The system checks they are train crew with no open spell, and opens a work spell starting now.
3. The system confirms the time they signed on.
4. At the end of their work, the crew member signs off.
5. The system closes the spell, ending now, and shows its hours.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-009-sequence.puml) · [state](diagrams/uc-009-state.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. sign on"] --> S2
  S2["2. check and open a spell"] --> S3
  S3["3. confirm the time"] --> S4
  S4["4. sign off"] --> S5
  S5["5. close the spell, show its hours"]
  S2 -- "2a. already signed on" --> E2a["refused"]
  S2 -- "2b. not train crew" --> E2b["refused"]
  S4 -- "4a. not signed on" --> E4a["refused"]
```

## Extensions

- **2a.** The crew member already has an open spell: the system refuses with "You are already signed on since 06:02." and nothing changes.
- **2b.** The person is not train crew: the system refuses with "Only train crew sign on here."
- **4a.** The crew member has no open spell: the system refuses with "You are not signed on."

### At any step

- **\*a.** The same sign-on or sign-off is sent twice: it counts once.
- **\*b.** The crew member did not sign off: the spell stays open until a payroll officer closes it with the end the crew member reports; the system notes it was closed by the payroll officer. An end before the start is refused with "The end must be after the start."

## Postconditions

- On success: the spell is recorded, open after step 2 and closed after step 5, and counts towards pay once closed.
- On any failure: nothing changes.

## Business rules

- At most one open spell per crew member (WorkSpell lifecycle). Overtime is worked out later, in UC-010 (RULE-016).

## Acceptance criteria

In [UC-009.feature](UC-009.feature).

## State

Moves a [WorkSpell](../../ontology/payroll/work-spell.md) from open to closed: [state](diagrams/uc-009-state.puml).

## Open questions

- OPEN-020: where and how crew sign on and off, and who may correct a spell
- OPEN-021: a spell across midnight or a week's end
- OPEN-027: whether crew may see their own spells

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | How is a spell the crew member forgot to close put right? | a payroll officer closes it with the end reported | assumed: the payroll officer closes it |
| 2026-12-26 | Can a crew member list their own spells (find by what they set)? | out for now: who sees what is OPEN-027 | assumed: out for now → OPEN-027 |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-009 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-009? | yes | not asked: only the user can approve; left for them |
