---
id: UC-012
uid: 01a2ac4d-36e5-728b-afa4-840407c304c0
type: usecase
title: Record maintenance on a train
level: user-goal
actor: Maintenance crew
secondary_actors: []
contexts: [train-health]
concepts: [MaintenanceRecord, MonitoredUnit, Train, MaintenanceRecorded]
extends: 
needs: []
requirement: [REQ-009]
realises: [FR-036, FR-037, FR-038, NFR-018]
status: approved
---

# UC-012: Record maintenance on a train

## Goal

The maintenance done on a train's unit is on record, never altered, correctable by a later record, and the train's history shows it with its alarms.

**Trigger:** A maintenance crew member finishes work on a train at a depot, or finds a mistake in an earlier record.

## Preconditions

- The maintenance crew member is signed in with the maintenance role.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-012-analysis-class.puml) · [robustness](diagrams/uc-012-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `showHistory(trainId)` | 1-2 | the caller may read maintenance | none: a query; records and alarms newest first | AC-012-01 |
| `recordMaintenance(trainId, unitId, work, parts)` | 3-4 | the caller has the maintenance role | a Recorded record kept with who and when; MaintenanceRecorded sent; an AtRisk unit made Normal | AC-012-02, AC-012-03, AC-012-05 |
| `correctRecord(recordId, work, parts)` | 3a | the record is Recorded | a new record naming it is kept; the earlier one is Corrected | AC-012-04 |
| `fitUnit(trainId, kind, safeRanges)` | 3d | the caller has the maintenance role | a MonitoredUnit Normal on the train | AC-012-07 |

## Design

The classes that do the work, each in the core, a port or an adapter of the train-health hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-012-design-sequence.puml) · [design class diagram](diagrams/uc-012-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive history, record, correct and fit | RecordMaintenanceService | application | controller | it is the use case |
| make a record and its correction | MaintenanceRecord | domain | creator | a record makes its correction (RULE-009) |
| return to Normal on maintenance | MonitoredUnit | domain | information expert | it holds its status |
| keep records | `health.RecordStore` | port | mechanism: keeping | decided once |
| keep units | `health.UnitStore` | port | mechanism: keeping | decided once |
| publish MaintenanceRecorded | `health.Events` | port | mechanism: messaging | decided once |
| refuse and say why | RecordMaintenanceService | application | mechanism: refusals | decided once |
| know the time of the record | `Clock` | port | mechanism: the time | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 history | core | `health.History`, `health.RecordStore`, `health.UnitStore` | `console/maintenance`, `store` |
| 3-5 record | core | `health.RecordMaintenance`, `health.Events` | `console/maintenance`, `messaging` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing: records are only added. |
| What else runs at the same time? | Two crew members may record work on the same unit at once: both are kept, each its own record; two corrections of the same record are both kept, and the earlier record is Corrected once. Readings and predictions (UC-011) run while a record lands: the unit's status change and the record are one transaction, and the next prediction starts from it. |
| How consistent is it? | One transaction for the record and the unit's status. |
| What if a part crashes mid-way? | The record is kept or not; never half. |
| What does the actor see while waiting? | The record at the top of the history. |
| What does it cost? | Nothing worth noting. |
| Pattern and decision | Append-only records (RULE-009). |

## Main success scenario

1. The maintenance crew member opens the train's maintenance history.
2. The system shows the history newest first: maintenance records and alarms, each with its unit.
3. The crew member records new work: the unit, the work done, the parts replaced; the system adds who and when.
4. The system keeps the record as Recorded, publishes MaintenanceRecorded, and, for a unit that was AtRisk, marks it Normal and restarts its prediction from this record (RULE-010).
5. The history shows the new record at the top.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-012-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [MaintenanceRecord lifecycle](../../ontology/train-health/diagrams/maintenance-record-states.puml) · [this use case's view of MaintenanceRecord](diagrams/uc-012-state.puml)

```mermaid
flowchart TD
  S1["1. Open the history"] --> S2
  S2["2. Newest first, with alarms"] --> S3
  S3["3. Record the work"] --> S4
  S4["4. Kept; prediction restarts"] --> S5
  S5["5. Shown at the top"]
  S3 -- "3a. correct a record" --> E3a["they open it and add a correction naming it"]
  S3 -- "3b. edit or delete" --> E3b["the system refuses: "Maintenance records cannot …"]
  S3 -- "3c. field missing" --> E3c["the system asks for it"]
  S3 -- "3d. new unit" --> E3d["the crew member fits it first, giving its kind a…"]
```

## Extensions

- **3a.** The crew member corrects an earlier record: they open it and add a correction naming it; the system keeps the correction as a new record and marks the earlier one Corrected, kept as it was and shown struck through beside its correction.
- **3b.** The crew member tries to edit or delete a record: the system refuses: "Maintenance records cannot be changed; add a correction".
- **3c.** A required field (unit or work done) is empty: the system asks for it; nothing is kept.
- **3d.** The unit is new to the train: the crew member fits it first, giving its kind and safe ranges; the system adds the unit as Normal and then records the work.

### At any step

- **\*a.** Someone without the maintenance role tries to record: refused: "Only the maintenance crew records maintenance".

## Postconditions

- On success: the record is kept, never changed; the history shows it newest first with alarms; the unit's prediction restarts from it.
- On any failure: nothing is kept; earlier records are unchanged.

## Business rules

- RULE-009: maintenance records are only added, never changed.
- RULE-010: prediction restarts from the last maintenance.

## Acceptance criteria

In [UC-012.feature](UC-012.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A record names the wrong part: a correction is added; the original stays | REQ-009 | adopted | AC-012-04 |

## Open questions

- OPEN-015: how long records are kept

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: can a maintenance record or a monitored unit be removed? | out: records by RULE-009, units are fitted again where they go | assumed: out: life_out [remove] on both |
| 2026-12-25 | Find by what you set: can the crew find records by unit or by date? | history by train, newest first; filter by unit | assumed: by train, newest first |
| 2026-12-25 | Can a record be deleted after a retention time? | left to OPEN-015 | assumed: left open |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-012 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-012? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
