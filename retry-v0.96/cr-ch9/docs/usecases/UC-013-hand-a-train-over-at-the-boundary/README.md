---
id: UC-013
uid: 01a2ac4d-36e8-71de-a1b1-0b72d2e9f8df
type: usecase
title: Hand a train over at the boundary
level: user-goal
actor: Dispatcher
secondary_actors: [NeighbourTrafficSystem]
contexts: [interchange, planning, network, tracking]
concepts: [TrainHandover, Train, TrainRoute, Region, NeighbourTrafficSystem, LogEntry]
extends: 
needs: [UC-001, UC-004]
requirement: [REQ-005]
realises: [FR-019, FR-020, FR-021, NFR-017]
status: approved
---

# UC-013: Hand a train over at the boundary

## Goal

A train passes between this network and a neighbouring operator's with both sides agreed in advance, and responsibility moves at the boundary point at a recorded time.

**Trigger:** An outgoing train's route reaches the boundary within the offer lead time (30 minutes), or a neighbour offers an incoming train.

## Preconditions

- The neighbour's link is up and authenticated (NFR-017).
- For an incoming train, a dispatcher controls the entry region.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-013-analysis-class.puml) · [robustness](diagrams/uc-013-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `receiveOffer(offer)` | 1-2 | the neighbour's exchange is authenticated | a TrainHandover Offered; shown to the controlling dispatcher | AC-013-01, AC-013-06 |
| `acceptHandover(handoverId)` | 3-4 | the handover is Offered; the caller controls the entry region | the handover is Accepted; the neighbour told | AC-013-02 |
| `refuseHandover(handoverId, reason)` | 3a | the handover is Offered; a reason is given | the handover is Refused; the neighbour told | AC-013-03 |
| `trainNearBoundary(trainId)` | 1a, 5, 5a | the train's route reaches the boundary | an outgoing offer is made; or, passing, the handover is Completed and logged; or, not accepted, the dispatcher warned | AC-013-04, AC-013-05, AC-013-07 |

## Design

The classes that do the work, each in the core, a port or an adapter of the interchange hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-013-design-sequence.puml) · [design class diagram](diagrams/uc-013-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive offers, answers and boundary events | HandOverTrainService | application | controller | it is the use case |
| offer, accept, refuse and complete by state | TrainHandover | domain | information expert | it holds its state (RULE-013) |
| know the routes reaching the boundary | `planning.Routes` | port | indirection | planning owns routes |
| know who controls the entry region | `network.Control` | port | mechanism: region control | decided once |
| send to and hear from the neighbour | `interchange.Neighbour` | port | protected variations | one adapter per neighbour (NFR-016) |
| sign and check exchanges | `neighbour-link` | driven adapter | mechanism: command authentication | decided once |
| keep handovers | `interchange.HandoverStore` | port | mechanism: keeping | decided once |
| log the moment responsibility moves | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | HandOverTrainService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 offer in | adapter | `interchange.NeighbourInbox` | `neighbour-link` |
| 3-4 answer | core | `interchange.Handover`, `network.Control`, `interchange.Neighbour` | `console/dispatcher`, `network-client`, `neighbour-link` |
| 1a, 5 boundary | core | `interchange.BoundaryWatch`, `planning.Routes`, `operations.Log` | `messaging`, `planning-client`, `log-client` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held across the wait; the handover's version orders answers from both sides. |
| What else runs at the same time? | The neighbour may withdraw its offer while the dispatcher accepts: whichever is kept first wins, and the other is told. Control of the entry region may be handed over (UC-007) while an offer waits: the offer moves to the new controller's display. The train keeps moving (UC-001) while the answer is pending: 5a covers arriving unanswered. A route change (UC-005) can take an outgoing train away from the boundary: the offer is withdrawn. |
| How consistent is it? | One transaction per answer in interchange; the neighbour is told after it commits and asked again until it acknowledges. |
| What if a part crashes mid-way? | The handover's state survives on the standby; the neighbour exchange is repeated, with the same ID, so a repeat has no further effect. |
| What does the actor see while waiting? | The offer listed as pending, with the train's expected time. |
| What does it cost? | One exchange per offer and answer. |
| Pattern and decision | An exchange per neighbour behind one port; the formats wait for OPEN-008. |

## Main success scenario

1. A neighbour offers an incoming train: identity, consist, boundary point and expected time.
2. The system records the TrainHandover as Offered and shows the offer to the dispatcher controlling the entry region.
3. The dispatcher accepts.
4. The system marks the handover Accepted, tells the neighbour, and adds the train to tracking so a route can be drawn for it (UC-004).
5. The train passes the boundary point: the system marks the handover Completed, moves responsibility for the train to this network, logs the time, and tells the neighbour.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-013-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrainHandover lifecycle](../../ontology/interchange/diagrams/train-handover-states.puml) · [this use case's view of TrainHandover](diagrams/uc-013-state.puml)

```mermaid
flowchart TD
  S1["1. Neighbour offers a train"] --> S2
  S2["2. Offered; shown"] --> S3
  S3["3. Dispatcher accepts"] --> S4
  S4["4. Accepted; neighbour told"] --> S5
  S5["5. Passes: Completed; logged"]
  S1 -- "1a. outgoing train" --> E1a["a train's route reaches the boundary within 30 m…"]
  S3 -- "3a. refuse" --> E3a["the system marks the handover Refused and tells …"]
  S3 -- "3b. no answer" --> E3b["the system reminds the dispatcher and tells the …"]
  S1 -- "1b. neighbour refuses" --> E1b["the system marks it Refused and alerts the dispa…"]
  S5 -- "5a. not accepted at the boundary" --> E5a["the system warns the dispatcher and treats the b…"]
  S1 -- "1c. forged exchange" --> E1c["the system refuses it, logs it and alerts the sy…"]
```

## Extensions

- **1a.** Outgoing: a train's route reaches the boundary within 30 minutes: the system offers the train to the neighbour (Offered) with its identity, consist, boundary point and expected time; the neighbour's acceptance makes it Accepted; at the boundary point responsibility moves to the neighbour (step 5).
- **3a.** The dispatcher refuses, giving a reason: the system marks the handover Refused and tells the neighbour; the train may not enter.
- **3b.** No dispatcher answers within 5 minutes: the system reminds the dispatcher and tells the neighbour "answer pending"; the offer stays Offered.
- **1b.** The neighbour refuses an outgoing train: the system marks it Refused and alerts the dispatcher, who stops or reroutes the train before the boundary (UC-009, UC-005).
- **5a.** A train approaches the boundary with its handover Refused or not Accepted: the system warns the dispatcher and treats the boundary as an obstruction, so protection (UC-008) warns and stops the train short.
- **1c.** An exchange from the neighbour fails its authentication check: the system refuses it, logs it and alerts the system operator (NFR-017).

### At any step

- **\*a.** The neighbour's link fails: the system alerts the system operator and the dispatchers of the boundary regions (UC-014); handovers in progress keep their state and resume when it returns.

## Postconditions

- On success: the train has passed with both sides agreed; responsibility moved at a recorded time.
- On any failure: the refused train has not crossed; the dispatcher was warned.

## Business rules

- RULE-013: responsibility moves at the boundary point.
- RULE-004: the controlling dispatcher of the entry region answers.
- RULE-011: exchanges are authenticated.

## Acceptance criteria

In [UC-013.feature](UC-013.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A neighbour's train is refused because the entry line is closed | REQ-005 | adopted | AC-013-03 |

## Open questions

- OPEN-008: which neighbours, and what they exchange

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long before the boundary is a train offered? | 30 minutes | assumed: 30 minutes |
| 2026-12-25 | How long may an incoming offer wait for the dispatcher? | 5 minutes, then remind | assumed: 5 minutes |
| 2026-12-25 | What if a refused train approaches anyway? | treat the boundary as an obstruction | assumed: obstruction |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-013 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-013? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
