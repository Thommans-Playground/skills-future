---
id: UC-007
uid: 01a2ac4d-36d9-706c-8397-2fa0f8288a1b
type: usecase
title: Hand over control of a region
level: user-goal
actor: Dispatcher
secondary_actors: []
contexts: [network]
concepts: [Region, ControlHandedOver]
extends: 
needs: []
requirement: [REQ-013]
realises: [FR-022, FR-023, NFR-018]
status: approved
---

# UC-007: Hand over control of a region

## Goal

Control of a region passes from one dispatcher to another, with exactly one in control at every moment.

**Trigger:** A shift ends, or work in a control centre is rebalanced.

## Preconditions

- The handing dispatcher controls the region.
- The receiving dispatcher is signed in with the dispatcher role.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `offerControl(regionId, toDispatcher)` | 1-2 | the caller controls the region | the region is HandoverOffered to the receiver | AC-007-01 |
| `acceptControl(regionId)` | 4-5 | the region is offered to the caller | the caller is the controller; the region is Controlled; ControlHandedOver sent; log entry written | AC-007-02, AC-007-06 |
| `declineControl(regionId)` | 3a, 3b | the region is HandoverOffered | the region is Controlled by the first dispatcher; the offer is cleared | AC-007-03 |

## Design

The classes that do the work, each in the core, a port or an adapter of the network hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive offer, accept and decline | HandOverControlService | application | controller | it is the use case |
| offer, accept, decline and refuse by state and person | Region | domain | information expert | it holds its controller and the offer (RULE-004) |
| keep the region | `network.RegionStore` | port | mechanism: keeping | decided once |
| publish ControlHandedOver | `network.Events` | port | mechanism: messaging | decided once |
| log the handover | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | HandOverControlService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-5 | core | `network.HandOverControl`, `network.RegionStore`, `network.Events`, `operations.Log` | `console/dispatcher`, `store`, `messaging`, `log-client` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held across the wait: the region's version makes accept and a late command race safely; the first dispatcher keeps control throughout the offer. |
| What else runs at the same time? | The first dispatcher keeps routing (UC-004), ordering (UC-009) and closing track (UC-006) while the offer waits; each such command checks control when it commits, so a command after the change is refused (*b). Protection (UC-008) sends warnings to whoever is controller when it warns; ControlHandedOver switches them. |
| How consistent is it? | One transaction changes the controller. |
| What if a part crashes mid-way? | Before the commit the first dispatcher is in control; after it, the receiver. Never neither. |
| What does the actor see while waiting? | The region shown as offered, still theirs. |
| What does it cost? | Nothing worth noting. |
| Pattern and decision | none |

## Main success scenario

1. The controlling dispatcher offers the region to another dispatcher.
2. The system marks the region HandoverOffered; the first dispatcher stays in control.
3. The receiving dispatcher sees the offer, with the region's open alerts, orders in force and closed sections.
4. The receiving dispatcher accepts.
5. The system makes the receiver the controller in one step, publishes ControlHandedOver, and logs it.
6. The first dispatcher's display turns read-only for the region; the receiver's turns live.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Region lifecycle](../../ontology/network/diagrams/region-states.puml) · [this use case's view of Region](diagrams/uc-007-state.puml)

```mermaid
flowchart TD
  S1["1. Offer the region"] --> S2
  S2["2. HandoverOffered; still in control"] --> S3
  S3["3. Receiver sees the state"] --> S4
  S4["4. Receiver accepts"] --> S5
  S5["5. Controller changes; logged"] --> S6
  S6["6. Displays swap"]
  S3 -- "3a. declined" --> E3a["the region stays with the first dispatcher, Cont…"]
  S3 -- "3b. taken back" --> E3b["the region stays Controlled by them"]
  S4 -- "4a. wrong receiver" --> E4a["the system refuses: "This region was not offered…"]
  S4 -- "4b. no answer" --> E4b["the system reminds both"]
```

## Extensions

- **3a.** The receiver declines: the region stays with the first dispatcher, Controlled.
- **3b.** The first dispatcher takes the offer back before it is accepted: the region stays Controlled by them.
- **4a.** Someone other than the dispatcher offered to tries to accept: the system refuses: "This region was not offered to you".
- **4b.** The offer is not answered in 10 minutes: the system reminds both; the first dispatcher stays in control.

### At any step

- **\*a.** Whatever happens, the region never has no controller and never two: the controller changes in one transaction (RULE-004).
- **\*b.** A command the first dispatcher sends just as the handover lands is refused if it arrives after the change: "You do not control this region".

## Postconditions

- On success: the receiver controls the region; the change is logged and published.
- On any failure: the first dispatcher still controls the region.

## Business rules

- RULE-004: one controlling dispatcher per region.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| Two dispatchers try to route in one region at once | REQ-013 | adopted | AC-007-05 |

## Open questions


## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Can a dispatcher hold several regions? | yes | assumed: yes |
| 2026-12-25 | Can control be taken without the holder offering it (holder absent)? | only by the system operator re-assigning it, logged | assumed: left out of this use case; the system operator assigns regions |
| 2026-12-25 | How long may an offer wait? | 10 minutes, then remind both | assumed: 10 minutes, remind |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-007 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-007? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
