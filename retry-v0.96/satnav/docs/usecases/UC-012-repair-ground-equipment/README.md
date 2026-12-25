---
id: UC-012
uid: 01a2adda-54a1-7900-a80f-90edd25fe2ac
type: usecase
title: Repair ground equipment
level: user-goal
actor: Maintainer
secondary_actors: [Operator]
contexts: [ground, operations]
concepts: [GroundEquipment, WorkOrder, GroundSite, Alert, GroundFaultDetected]
extends:
needs: []
requirement: [REQ-005, REQ-007]
realises: [FR-040, FR-041, FR-042, NFR-027, NFR-008]
status: draft
---

# UC-012: Repair ground equipment

## Goal

A faulty or due-for-maintenance piece of ground equipment is repaired and back as a standby for its twin, without the service ever depending on a unit that is out.

**Trigger:** The equipment monitor reports a fault, or a maintainer plans maintenance.

## Preconditions

- The equipment has a twin (NFR-008).
- The maintainer is signed in with the maintainer role.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-012-analysis-class.puml) · [robustness](diagrams/uc-012-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `reportFault(equipment, fault)` | 1, 2 | the equipment is `InService` or `Standby` | its twin carries the function; the equipment `OutOfService`; a WorkOrder `Open`; `ground.fault_detected` published | AC-012-01, AC-012-02 |
| `listWorkOrders()` | 3 | none | none: open work orders with their equipment and age | AC-012-03 |
| `takeOutOfService(equipment, maintainer)` | 2a | the twin is `Standby` and healthy | the twin `InService`; the equipment `OutOfService`; a work order `Open` | AC-012-04, AC-012-05 |
| `startRepair(workOrder, maintainer)` | 4 | the work order is `Open` | the work order `InProgress`; the equipment `UnderRepair` | AC-012-06 |
| `returnToService(workOrder, testResult)` | 5, 6 | the acceptance test passed | the equipment `Standby`; the work order `Closed` with the repair time | AC-012-07, AC-012-08 |
| `cancelWorkOrder(workOrder, reason)` | 3a | the work order is `Open` | the work order `Cancelled` with its reason | AC-012-09, AC-012-10 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Ground hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-012-design-sequence.puml) · [design class diagram](diagrams/uc-012-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the repair operations | RepairEquipmentService | application | controller | it is the use case |
| refuse to go out of service with no healthy twin | GroundEquipment | domain | information expert | RULE-011 |
| move through repair states | WorkOrder | domain | information expert |  |
| make a work order from a fault | WorkOrder | domain | creator |  |
| move the function to the twin | EquipmentControl | port | mechanism: failover |  |
| keep equipment and work orders | WorkOrders | port | mechanism: keeping |  |
| tell others of the fault | EventPublisher | port | mechanism: events |  |
| alert the maintainer and operator | AlertSink | port | mechanism: alerting |  |
| check the maintainer role | RepairEquipmentService | application | mechanism: who may do what |  |
| record the repair | AuditTrail | port | mechanism: audit |  |
| time the repair | Clock | port | mechanism: time |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | A unit and its twin are changed together: one maintainer's action on a pair at a time. |
| What else runs at the same time? | UC-010 and UC-011 may fail over the same site's power or links during a repair: the repair goes on, but the operator is alerted if a second unit of the pair fails. UC-002 and UC-003 use the stations being repaired: the twin carries them. UC-013 may install a release on the same unit: a unit under repair takes no installation. |
| How consistent is it? | Equipment and its twin in one service; work order saved with them. |
| What if a part crashes mid-way? | A function moved but not recorded is read back from the equipment monitor on restart. |
| What does the actor see while waiting? | The maintainer sees the work order and the twin's health. |
| What does it cost? | Maintainer time; spares. |
| Pattern and decision | none |

## Main success scenario

1. The equipment monitor reports a fault on a piece of ground equipment.
2. The system moves its function to its twin, marks it out of service, opens a work order, and alerts the maintainers.
3. A maintainer looks at the open work orders and takes this one.
4. The maintainer starts the repair.
5. The maintainer repairs the unit and runs its acceptance test.
6. The test passes: the maintainer returns the unit; the system makes it the standby for its twin and closes the work order with its repair time.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-012-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [GroundEquipment lifecycle](../../ontology/ground/diagrams/ground-equipment-states.puml) · [how GroundEquipment moves here](diagrams/uc-012-state.puml)

```mermaid
flowchart TD
  S1["1. The equipment monitor reports a fault on a piece of ground e"]
  S2["2. The system moves its function to its twin, marks it out of s"]
  S3["3. A maintainer looks at the open work orders and takes this on"]
  S4["4. The maintainer starts the repair."]
  S5["5. The maintainer repairs the unit and runs its acceptance test"]
  S6["6. The test passes: the maintainer returns the unit; the system"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S2 -- "2a. The unit is due for planned maintenance," --> E0["the maintainer takes it out of service; the system firs"]
  S2 -- "2b. The twin is not healthy" --> E1["the system refuses to take the unit out: 'Its twin is n"]
  S3 -- "3a. The fault cleared or was false" --> E2["the maintainer cancels the work order with a reason; th"]
  S5 -- "5a. The acceptance test fails" --> E3["the system refuses to return the unit: 'Acceptance test"]
  S6 -- "6a. The repair took longer than 4 hours" --> E4["the work order is closed with its time; it counts again"]
```

## Extensions

- **2a.** The unit is due for planned maintenance, not faulty: the maintainer takes it out of service; the system first moves its function to its twin
- **2b.** The twin is not healthy: the system refuses to take the unit out: "Its twin is not ready to take over"; for a fault, the operator and supervisor are alerted that the function has no twin
- **3a.** The fault cleared or was false: the maintainer cancels the work order with a reason; the unit returns to standby
- **5a.** The acceptance test fails: the system refuses to return the unit: "Acceptance test failed; the unit stays under repair"
- **6a.** The repair took longer than 4 hours: the work order is closed with its time; it counts against the mean repair time (NFR-027)

### At any step

- **\*a.** The person is not a maintainer: the system refuses: "Your role cannot do this."

## Postconditions

- On success: the unit is back as a standby; the work order closed with its repair time.
- On any failure: no function was ever left without a working unit by a maintainer's action.

## Business rules

- RULE-011: out of service only behind a twin.

## Acceptance criteria

In [UC-012.feature](UC-012.feature).

## Open questions

- OPEN-012: a fault common to both twins
- OPEN-003: failure handling

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does a fault move the function to the twin with no maintainer action? | yes | assumed, not asked |
| 2026-12-25 | Does a repaired unit return as standby, not as the unit in service? | yes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-012 first? | yes | not asked: nobody could answer; left for the user |
