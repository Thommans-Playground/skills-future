---
id: UC-008
uid: 01a2ac4d-36db-7cd5-baff-c0a47f0a623f
type: usecase
title: Protect trains from collision
level: system-step
actor: none
secondary_actors: [OnboardComputer, Train engineer, Dispatcher]
contexts: [protection, tracking, planning, network]
concepts: [Conflict, SafeSeparation, MovementOrder, Train, TrainPosition, TrainRoute, Region, OnboardComputer, PositionUpdated, TrainWentSilent, RouteIssued, ConflictPredicted, StopCommanded, LogEntry]
extends: UC-001
needs: [UC-001, UC-004]
requirement: [REQ-006]
realises: [FR-024, FR-025, FR-026, FR-029, FR-030, NFR-004, NFR-005, NFR-009]
status: approved
---

# UC-008: Protect trains from collision

## Goal

No two trains come closer than their safe separation: a predicted conflict is warned early, and a train is stopped automatically when braking must start and no one has removed the conflict.

**Trigger:** Positions change (PositionUpdated from UC-001), a train goes silent (TrainWentSilent), or a route is issued (RouteIssued): each starts a prediction cycle. No actor starts it.

## Preconditions

- Positions are being tracked (UC-001).
- Routes say where trains will go (UC-004); a train with no route is projected along its track.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-008-analysis-class.puml) · [robustness](diagrams/uc-008-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `recordConflicts(region)` | 1-3 | positions for the region are kept | each pair predicted to lose separation has a Conflict; ConflictPredicted sent for each new one | AC-008-01, AC-008-05, AC-008-06, AC-008-07 |
| `warn(conflictId)` | 4 | the Conflict is Warned | the dispatcher and both cabs are warned; the warning is logged | AC-008-02 |
| `clear(conflictId)` | 5 | the Conflict is predicted no more | the Conflict is Cleared; the warnings end; logged | AC-008-03 |
| `stopTrain(conflictId)` | 5a | braking must start and no order removed the conflict | an automatic-stop MovementOrder in force; the brake command sent; StopCommanded sent; the dispatcher told; logged | AC-008-04, AC-008-08 |

## Design

The classes that do the work, each in the core, a port or an adapter of the protection hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive each cycle's trigger | ProtectTrainsService | application | controller | it is the use case |
| project pairs and compare with separation | ConflictPredictor | domain | information expert | it holds the projection and RULE-007 |
| work out a train's safe separation | SafeSeparation | domain | information expert | it holds the braking distance and margin |
| record, update, clear and escalate a conflict | Conflict | domain | creator | a conflict makes its automatic stop |
| make the automatic stop | MovementOrder | domain | information expert | it holds its kind and status (RULE-008) |
| know the region's controller | `network.Control` | port | mechanism: region control | the warning goes to the controller |
| warn cabs and command brakes | `protection.Onboard` | port | protected variations | onboard protocol |
| sign the brake command | `onboard-link` | driven adapter | mechanism: command authentication | decided once |
| keep conflicts and orders | `protection.ConflictStore`, `protection.OrderStore` | port | mechanism: keeping | decided once |
| publish ConflictPredicted and StopCommanded | `protection.Events` | port | mechanism: messaging | decided once |
| log every warning, stop and clearing | `operations.Log` | port | mechanism: the log | decided once |
| survive a node failure | `node-agent` | driven adapter | mechanism: redundancy | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 positions and routes | adapter | `protection.Predict` | `messaging` |
| 2-3 predict, record | core | `protection.ConflictStore` | `store` |
| 4 warn | core | `protection.Onboard`, `network.Control` | `onboard-link`, `network-client` |
| 5a stop | core | `protection.Onboard`, `protection.OrderStore` | `onboard-link`, `store` |
| 6 log | core | `operations.Log` | `log-client` |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Warned | conflict predicted; dispatcher and engineers warned | protection | `Warned` |
| 2A. Cleared | removed by an order, a route change or braking | protection | `Cleared` |
| 2B. Intervened | braking point reached: automatic stop in force | protection | `Intervened` |
| 3. Released | after 2B, the dispatcher releases the stop (UC-010) | protection | `Cleared`, order `Released` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing across cycles; each cycle reads one consistent set of positions (the newest per train) and writes conflicts and stops in one transaction. |
| What else runs at the same time? | Positions arrive every second for every train (UC-001) while a cycle runs: the cycle works on a snapshot, never on a half-updated set, and the next cycle takes the newer ones. A dispatcher may order the same train (UC-009) or change its route (UC-005) during a cycle: an order already in force counts as removing the conflict only once acknowledged. A release (UC-010) may be asked while the conflict still stands: it is refused. A control handover (UC-007) changes who is warned. |
| How consistent is it? | One transaction per cycle for conflicts and the automatic stop; the brake command is sent after it commits and repeated until confirmed (5b). |
| What if a part crashes mid-way? | The standby has every conflict and order in force; a cycle in flight restarts on the newest positions within the second. |
| What does the actor see while waiting? | Dispatcher and engineers see the warning until it clears or the train stops. |
| What does it cost? | Every pair of trains on shared or converging track, every cycle; the count is unknown (OPEN-007). |
| Pattern and decision | Fail safe (missing data is danger, RULE-006). The look-ahead and margin wait for the safety standard (OPEN-001). No ADR. |

## Main success scenario

1. The system takes the latest positions, speeds and routes of the trains in a region.
2. For each pair of trains on the same or converging track, the system projects their movement over the look-ahead time and compares their distance with the following train's safe separation: braking distance at its speed plus the margin (RULE-007).
3. A pair is predicted to come closer than its safe separation: the system records a Conflict and publishes ConflictPredicted.
4. The system warns the dispatcher controlling the region and the engineers of both trains, naming the trains and the place; the cabs show the warning in red with a continuous tone.
5. The next cycles find the conflict removed, by the dispatcher's order (UC-009), a route change (UC-005) or the engineers' own braking: the system marks the Conflict Cleared and ends the warnings.
6. The system logs the warning and its clearing.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Conflict lifecycle](../../ontology/protection/diagrams/conflict-states.puml) · [this use case's view of Conflict](diagrams/uc-008-state.puml) · [cab modes](../UC-009-order-a-train/diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Take positions and routes"] --> S2
  S2["2. Project pairs; compare with separation"] --> S3
  S3["3. Conflict: record, publish"] --> S4
  S4["4. Warn dispatcher and engineers"] --> S5
  S5["5. Removed: Cleared"] --> S6
  S6["6. Log"]
  S5 -- "5a. braking point reached" --> E5a["the system commands that train's onboard compute…"]
  S5 -- "5b. brake not confirmed" --> E5b["the system repeats it and alerts the dispatcher …"]
  S1 -- "1a. silent train" --> E1a["the system treats it as occupying its last known…"]
  S1 -- "1b. degraded position" --> E1b["the system widens its position by its estimated …"]
  S3 -- "3a. same conflict again" --> E3a["the system updates it rather than raising a seco…"]
```

## Extensions

- **5a.** The conflict reaches the point where the following train must start braking and no order has removed it: the system commands that train's onboard computer to brake to a stop, records an automatic stop as a MovementOrder in force, publishes StopCommanded, and tells the dispatcher. The train stays stopped until a dispatcher releases it (UC-010).
- **5b.** The onboard computer does not confirm the brake command within 1 second: the system repeats it and alerts the dispatcher "T101 has not confirmed the stop"; the onboard protection already fitted remains (CTX-004).
- **1a.** A train is Silent (TrainWentSilent): the system treats it as occupying its last known section plus its braking distance at its last speed (RULE-006), warns the dispatcher, and predicts the others against that.
- **1b.** A train's position is degraded: the system widens its position by its estimated accuracy before projecting.
- **3a.** The same pair is already in a Conflict: the system updates it rather than raising a second one.

### At any step

- **\*a.** A prediction cycle does not finish within 1 second (NFR-004): the system alerts the system operator and the dispatchers of the region, and the next cycle starts from the newest positions.
- **\*b.** The active protection node fails: the standby takes over with every Conflict and order in force (UC-014); the cycle restarts at once.

## Postconditions

- On success: every predicted conflict was warned, then cleared or acted on by an automatic stop that stays in force until released; each step is logged.
- On any failure: a train that cannot be confirmed safe is treated as a danger, never as clear.

## Business rules

- RULE-006: a silent train fills its last section and braking distance.
- RULE-007: trains keep safe separation.
- RULE-008: the system never releases a stop itself.
- RULE-011: brake commands are authenticated.

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A follower closes faster than it can brake: warn, then stop it | REQ-006 | adopted | AC-008-02, AC-008-04 |
| A train goes silent in a tunnel | REQ-006 | adopted | AC-008-05 |
| The conflict clears but no one released the stop | REQ-006 | adopted | AC-008-08 |

## Open questions

- OPEN-001: the safety integrity level, look-ahead and margin the standard sets
- OPEN-003: whether the system may stop a train by itself
- OPEN-007: how many trains a cycle covers

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: does a use case change a Conflict? | in: each cycle updates it (3a), clears it (5) or escalates it (5a) | assumed: in: recordConflicts updates it; life.py's word list does not see it |
| 2026-12-25 | What does the system do when braking must start and nothing removed the conflict? | command a stop, as a last resort | assumed: command a stop |
| 2026-12-25 | Is a degraded position widened by its accuracy? | yes | assumed: yes |
| 2026-12-25 | Does a cleared conflict release the stop? | no: only a dispatcher (RULE-008) | assumed: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-008 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-008? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
