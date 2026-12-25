---
id: UC-009
uid: 01a2ac4d-36df-7a0d-b7c2-8e021f3c5cce
type: usecase
title: Order a train to slow, stop or hold
level: user-goal
actor: Dispatcher
secondary_actors: [Train engineer, OnboardComputer]
contexts: [protection, network]
concepts: [MovementOrder, Train, Region, Conflict, OnboardComputer, LogEntry]
extends: 
needs: [UC-001]
requirement: [REQ-006]
realises: [FR-027, FR-030, NFR-014, NFR-017]
status: approved
---

# UC-009: Order a train to slow, stop or hold

## Goal

A train obeys the dispatcher's order to slow to a speed, stop, or hold where it stands, acknowledged in the cab, until the dispatcher releases it.

**Trigger:** The dispatcher sees a risk or a need: a conflict warning (UC-008), an obstruction, a failure prediction (UC-011), or a regulating decision.

## Preconditions

- The dispatcher controls the train's region (RULE-004).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-009-analysis-class.puml) · [robustness](diagrams/uc-009-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `submitOrder(trainId, kind, speed?)` | 1-2 | the dispatcher controls the region | a MovementOrder Issued for the train, sent to the cab; logged | AC-009-01, AC-009-04, AC-009-05, AC-009-07 |
| `acknowledgeOrder(orderId)` | 3-4 | the order is Issued | the order is InForce; logged | AC-009-02 |

## Design

The classes that do the work, each in the core, a port or an adapter of the protection hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-009-design-sequence.puml) · [design class diagram](diagrams/uc-009-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive order and acknowledgement | OrderTrainService | application | controller | it is the use case |
| make the order, check speed and strictness | MovementOrder | domain | creator | an order knows its kind and what it replaces |
| check control | `network.Control` | port | mechanism: region control | decided once |
| send the order to the cab | `protection.Onboard` | port | protected variations | onboard protocol |
| sign it | `onboard-link` | driven adapter | mechanism: command authentication | decided once |
| keep the order | `protection.OrderStore` | port | mechanism: keeping | decided once |
| log the order and its acknowledgement | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | OrderTrainService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 order | core | `protection.OrderTrain`, `network.Control`, `protection.OrderStore`, `protection.Onboard` | `console/dispatcher`, `network-client`, `store`, `onboard-link` |
| 3-4 acknowledge | adapter | `protection.OrderTrain` | `cab/order-ack` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held; one order per train in force at a time, guarded by a unique constraint. |
| What else runs at the same time? | Protection's cycle (UC-008) may stop the same train automatically while the order waits for acknowledgement: the automatic stop is stricter and stands; the order is kept as well. Positions keep arriving (UC-001). A handover (UC-007) during the order changes who may release it. A route change (UC-005) to the same train is independent: the order limits speed whatever the route. |
| How consistent is it? | One transaction for the order; the cab is told after it commits and asked again until it answers. |
| What if a part crashes mid-way? | The standby holds the order; an unanswered cab is asked again. |
| What does the actor see while waiting? | The order shown as issued, then in force once acknowledged. |
| What does it cost? | One message to the cab, repeated until acknowledged. |
| Pattern and decision | none |

## Main success scenario

1. The dispatcher selects the train on the display and chooses an order: slow to a speed, stop, or hold where it stands.
2. The system records the order as Issued, sends it to the train's onboard computer, and logs it.
3. The cab enters order mode: the order flashes with a tone. The train engineer presses the acknowledge key.
4. The system marks the order InForce and shows it on the display beside the train; the cab keeps it in its corner.
5. The train complies: its positions (UC-001) show it slowing, stopped or held.
6. The order stays in force until the dispatcher releases it (UC-010).

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-009-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [MovementOrder lifecycle](../../ontology/protection/diagrams/movement-order-states.puml) · [this use case's view of MovementOrder](diagrams/uc-009-state.puml) · [cab modes](diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Select train, choose order"] --> S2
  S2["2. Issued; sent; logged"] --> S3
  S3["3. Cab flashes; engineer ACKs"] --> S4
  S4["4. InForce; shown"] --> S5
  S5["5. Train complies"] --> S6
  S6["6. In force until released"]
  S1 -- "1a. not in control" --> E1a["the system refuses: "You do not control this reg…"]
  S1 -- "1b. bad speed" --> E1b["the system asks for a valid speed"]
  S3 -- "3a. wrong key" --> E3a["the order keeps flashing"]
  S3 -- "3b. no acknowledgement" --> E3b["the system alerts the dispatcher "T101 has not a…"]
  S5 -- "5a. does not comply" --> E5a["the system alerts the dispatcher"]
  S1 -- "1c. order already in force" --> E1c["the new order replaces it only if it is stricter…"]
```

## Extensions

- **1a.** The dispatcher does not control the train's region: the system refuses: "You do not control this region".
- **1b.** A slow order's speed is above the section's limit or not a number: the system asks for a valid speed.
- **3a.** The engineer presses any key but acknowledge: the order keeps flashing.
- **3b.** No acknowledgement within 15 seconds: the system alerts the dispatcher "T101 has not acknowledged the order", repeating every 15 seconds; the order stays Issued.
- **5a.** The train does not comply within its braking distance (a slow or stop order still exceeded): the system alerts the dispatcher; protection (UC-008) acts if a conflict follows.
- **1c.** An order is already in force for the train: the new order replaces it only if it is stricter (stop over slow); otherwise the system asks the dispatcher to release the old one first.

### At any step

- **\*a.** The order fails the cab's authentication check: the cab refuses it; the system alerts the dispatcher and logs it (RULE-011).
- **\*b.** The dispatcher submits the same order twice: the second has no further effect.

## Postconditions

- On success: the order is InForce, acknowledged, shown on the display and in the cab, and logged.
- On any failure: no order is in force; the dispatcher has been told why.

## Business rules

- RULE-004: only the controlling dispatcher orders.
- RULE-008: an order stays until the controlling dispatcher releases it.
- RULE-011: orders are authenticated.

## Acceptance criteria

In [UC-009.feature](UC-009.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A slow order to 40 mph needs the engineer's acknowledgement; without it the dispatcher is told | REQ-006 | adopted | AC-009-02, AC-009-03 |

## Open questions

- OPEN-017: whether a dispatcher may brake a train whose cab does not answer
- OPEN-018: what the existing cab can show and which keys it has

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: can an order in force be changed? | out: a stricter order replaces it, a release ends it | assumed: out: life_out [change] on MovementOrder |
| 2026-12-25 | How long may an order wait for acknowledgement? | 15 s, then alert, repeating | assumed: 15 s, repeat |
| 2026-12-25 | Can a second order replace one in force? | only a stricter one | assumed: only a stricter one |
| 2026-12-25 | Which key acknowledges in the cab? | the existing acknowledge key | assumed: the existing acknowledge key, kept in OPEN-018 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-009 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-009? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
