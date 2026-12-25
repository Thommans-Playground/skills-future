---
id: UC-010
uid: 01a2ac4d-36e1-7e54-a86a-f04e86659aa1
type: usecase
title: Release a stopped or slowed train
level: user-goal
actor: Dispatcher
secondary_actors: [Train engineer, OnboardComputer]
contexts: [protection, network]
concepts: [MovementOrder, Conflict, Train, Region, OnboardComputer, LogEntry]
extends: 
needs: [UC-008, UC-009]
requirement: [REQ-006]
realises: [FR-028, FR-030]
status: approved
---

# UC-010: Release a stopped or slowed train

## Goal

A train held by an automatic stop or a manual order may move again, because the controlling dispatcher released it once no conflict remains.

**Trigger:** The danger behind an automatic stop (UC-008) or an order (UC-009) has passed.

## Preconditions

- An automatic stop or a manual order is in force for the train.
- The dispatcher controls the train's region.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-010-analysis-class.puml) · [robustness](diagrams/uc-010-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `releaseOrder(orderId)` | 1-3 | the order is InForce | the order is Released; logged; the cab told | AC-010-01, AC-010-02, AC-010-03, AC-010-04 |

## Design

The classes that do the work, each in the core, a port or an adapter of the protection hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-010-design-sequence.puml) · [design class diagram](diagrams/uc-010-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the release | ReleaseTrainService | application | controller | it is the use case |
| release only when clear | MovementOrder | domain | information expert | it holds its state (RULE-008) |
| know whether a conflict remains | Conflict | domain | information expert | it holds the train pair and its state |
| check control | `network.Control` | port | mechanism: region control | decided once |
| tell the cab | `protection.Onboard` | port | protected variations | onboard protocol |
| keep the order | `protection.OrderStore` | port | mechanism: keeping | decided once |
| log the release | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | ReleaseTrainService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-3 | core | `protection.OrderTrain`, `network.Control`, `protection.ConflictStore`, `protection.OrderStore`, `protection.Onboard` | `console/dispatcher`, `network-client`, `store`, `onboard-link` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held; the release and the conflict check are one transaction in protection. |
| What else runs at the same time? | Protection's cycle (UC-008) may raise a new conflict for the train just as the release is asked: the release reads the open conflicts in the same transaction, so a conflict committed first refuses it; a conflict raised after the release leads to a new warning and, if needed, a new stop. A handover (UC-007) changes who may release. |
| How consistent is it? | One transaction in protection. |
| What if a part crashes mid-way? | Released or not, never half; the cab is told again. |
| What does the actor see while waiting? | The train shown released; the cab's confirmation follows. |
| What does it cost? | Nothing worth noting. |
| Pattern and decision | none |

## Main success scenario

1. The dispatcher selects the train and asks to release its order or automatic stop.
2. The system checks that the dispatcher controls the region and that no conflict remains for the train (RULE-008).
3. The system marks the order Released, logs it, and tells the cab.
4. The cab leaves its order or braking mode and shows the train's route again; the engineer may move under the route's authority.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-010-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [MovementOrder lifecycle](../../ontology/protection/diagrams/movement-order-states.puml) · [this use case's view of MovementOrder](diagrams/uc-010-state.puml) · [cab modes](../UC-009-order-a-train/diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Ask to release"] --> S2
  S2["2. Check control, no conflict"] --> S3
  S3["3. Released; logged; cab told"] --> S4
  S4["4. Cab back to driving"]
  S2 -- "2a. conflict remains" --> E2a["the system refuses: "A conflict remains for this…"]
  S2 -- "2b. not in control" --> E2b["the system refuses: "You do not control this reg…"]
  S3 -- "3a. cab does not confirm" --> E3a["the system repeats it and tells the dispatcher "…"]
```

## Extensions

- **2a.** A conflict remains for the train: the system refuses: "A conflict remains for this train"; the order stays InForce.
- **2b.** The dispatcher does not control the region: the system refuses: "You do not control this region".
- **3a.** The cab does not confirm the release within 10 seconds: the system repeats it and tells the dispatcher "T101 has not confirmed the release"; the order stays Released in the records.

### At any step

- **\*a.** The system never releases an order itself, even when the conflict clears (RULE-008).

## Postconditions

- On success: the order is Released and logged; the cab is back in driving mode.
- On any failure: the order stays in force.

## Business rules

- RULE-008: only the controller releases, and only when clear.

## Acceptance criteria

In [UC-010.feature](UC-010.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| The conflict clears but no one released the stop: the train stays stopped | REQ-006 | adopted | AC-010-01 |

## Open questions


## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | May a dispatcher release while a conflict remains, on their own judgement? | no | assumed: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-010 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-010? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
