---
id: UC-008
uid: 01a2affb-852b-7c9e-82ce-e015f881a41d
type: usecase
title: Log maintenance
level: user-goal
actor: Maintenance engineer
secondary_actors: [Dispatcher]
contexts: [train-health, railway]
concepts: [MaintenanceRecord, OnboardSystem, Train]
extends:
needs: []
requirement: [REQ-008, REQ-002]
realises: [FR-021, FR-022]
status: approved
---

# UC-008: Log maintenance

## Goal

Each maintenance job is recorded for good against the train and onboard system it was done on, and the history of a train can be read, whole or for one onboard system.

**Trigger:** A maintenance engineer finishes a job on a train; or someone wants a train's maintenance history.

## Preconditions

- The maintenance engineer is signed in.

## Analysis

A maintenance record is made once and never changed (RULE-015). Diagrams: [analysis class diagram](diagrams/uc-008-analysis-class.puml) · [robustness](diagrams/uc-008-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `recordMaintenance(train, system, job)` | 2 | the person is a maintenance engineer; the train and system are known | a MaintenanceRecord is made with the train, system, work done, who and when; it is never changed (RULE-015) | AC-008-01, AC-008-03, AC-008-04, AC-008-06 |
| `listMaintenance(train, system?)` | 4 | the person is a maintenance engineer or a dispatcher of the train's region | nothing changes; the train's records are returned newest first, for one onboard system if one is named | AC-008-02, AC-008-05 |

## Design

Placed in the train-health hexagon, behind the console's maintenance screen. Diagrams: [design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the engineer's operations | LogMaintenanceService | application | controller | it is the use case |
| make the record | MaintenanceRecord | domain | creator | it is its own root |
| refuse changes (RULE-015) | MaintenanceRecord | domain | information expert | it has no change operation |
| know trains and systems | `health.Network` | port | protected variations | railway owns them |
| save and list records | `health.Store` | port | mechanism: history | kept for good, decided once |
| check the person's role | LogMaintenanceService | application | mechanism: who may do what | decided once |
| report a refusal per field | LogMaintenanceService | application | mechanism: refusals | decided once |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1, 3 the maintenance screen | driving adapter | `health.Maintenance` | `api/health`, behind the `console` |
| 2 record | core | `health.Store`, `health.Network` | `store/postgres`, `railway/client` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: an insert |
| What else runs at the same time? | UC-007 reads the history for its next prediction |
| How consistent is it? | one insert |
| What if a part crashes mid-way? | an Idempotency-Key makes a resent record count once |
| What does the actor see while waiting? | the form stays filled until the record is confirmed |
| What does it cost? | a few records a day per train |
| Pattern and decision | none |

## Main success scenario

1. The maintenance engineer records a job: the train, the onboard system, the work done and when.
2. The system checks the train and system are known and the fields are filled, and records the job for good.
3. The system confirms the record.
4. Someone asks for the train's maintenance history, perhaps for one onboard system.
5. The system shows the records newest first.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. record a job"] --> S2
  S2["2. check and record"] --> S3
  S3["3. confirm"] --> S4
  S4["4. ask for history"] --> S5
  S5["5. show newest first"]
  S2 -- "2a. unknown train or system" --> E2a["refused"]
  S2 -- "2b. field missing" --> E2b["refused per field"]
  S4 -- "4a. not allowed" --> E4a["refused"]
```

## Extensions

- **2a.** The train or onboard system is unknown: the system refuses with "We could not find that train." or names the system; nothing is recorded.
- **2b.** A field is missing or invalid, such as a date in the future: the system names each field beside it; nothing is recorded.
- **4a.** The person is a dispatcher of another region, or a driver: the system refuses with "You cannot do this for that region."

### At any step

- **\*a.** The engineer sends the same record twice: it is recorded once.
- **\*b.** Someone tries to change or delete a record: there is no way to; a correction is a new record that names the one it corrects (RULE-015).

## Postconditions

- On success: the job is recorded for good and appears in the train's history.
- On any failure: nothing is recorded.

## Business rules

- RULE-015: maintenance records are never changed

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## State

No lifecycle: a maintenance record is never changed (RULE-015).

## Open questions

- OPEN-014: how long records are kept

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | How is a wrong record corrected? | a new record that names the one it corrects | assumed: a correcting record |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-008 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-008? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-008? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
