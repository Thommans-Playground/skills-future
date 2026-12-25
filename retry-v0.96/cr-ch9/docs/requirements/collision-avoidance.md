# Collision avoidance

Keep trains apart: predict conflicts, warn, stop a train automatically when no one acts in time, and let the dispatcher intervene by hand.

```mermaid
flowchart LR
  P["Train positions"] --> C["Conflict prediction"]
  C -- "warning" --> D["Dispatcher"]
  C -- "warning" --> TE["Train engineer"]
  C -- "automatic stop" --> OB["Onboard computer"]
  D -- "slow, stop, hold, release" --> OB
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-024 | The system shall predict, every cycle, for each pair of trains on the same or converging track, whether they will come closer than their safe separation within the look-ahead time. | Must | Approved | REQ-006 |
| FR-025 | When a separation conflict is predicted, the system shall warn the dispatcher controlling the region and the engineers of both trains, naming the trains and the place. | Must | Approved | REQ-006 |
| FR-026 | If a predicted conflict reaches the point where a train must start braking to keep its safe separation, and no order has removed the conflict, then the system shall command that train's onboard computer to brake to a stop. | Must | Approved | REQ-006 |
| FR-027 | The system shall let the dispatcher controlling a region order a train in it to slow to a given speed, stop, or hold where it stands. | Must | Approved | REQ-006 |
| FR-028 | The system shall let only the dispatcher controlling a train's region release an automatic stop or a manual order, and only once no conflict remains for that train. | Must | Approved | REQ-006 |
| FR-029 | If a train's position has not been updated within its staleness limit, then the system shall treat the train as occupying its last known section plus its braking distance, and warn the dispatcher. | Must | Approved | REQ-006 |
| FR-030 | The system shall record every conflict warning, automatic stop, manual order, acknowledgement and release, with its time, trains, positions and who acted. | Must | Approved | REQ-006 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-004 | Time budget (prediction) | Each prediction cycle covers every train in a region and ends within 1 s of the positions it uses (assumed, OPEN-012) | cycle timings in a simulation at the region's peak load | Must | Approved | REQ-006, CTX-002 |
| NFR-005 | Warning lead time at 250 mph | For trains up to 250 mph, a conflict warning reaches the dispatcher and engineers at least the look-ahead time before braking must start; the look-ahead time itself is unknown (OPEN-001) | simulation of converging trains at 250 mph | Must | Approved | REQ-006, CTX-002 |

## Requests

### REQ-006: Help avoid collisions

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Help avoid collisions, both automatically and by manual intervention.

**Story:** As a dispatcher (assumed), I want the system to see a collision coming, act on it by itself when there is no time, and let me intervene by hand, so that no two trains meet.

**Why:** the brief asks for passengers and cargo to be carried safely, with safety an integral by-product.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A following train closes on the one ahead faster than it can brake: both engineers and the dispatcher are warned, then the follower is stopped | us | adopted | AC-008-02, AC-008-04 |
| The dispatcher orders a train to slow to 40 mph: the engineer must acknowledge; with no acknowledgement in time the dispatcher is told | us | adopted | AC-009-02, AC-009-03 |
| A train goes silent in a tunnel: it is treated as filling its last section plus its braking distance | us | adopted | AC-008-05 |
| The conflict clears but the dispatcher has not released the stop: the train stays stopped | us | adopted | AC-008-08, AC-010-01 |

## Out of scope

- The onboard automatic train protection already fitted, which keeps working whatever this system does (CTX-004).

## Open questions

- OPEN-001: which standards apply, and the safety integrity level
- OPEN-003: what the system may command, and who holds the final safety authority
- OPEN-012: the rates of the time budget

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | May the system stop a train by itself? | yes, as a last resort when braking must start and no order removed the conflict | assumed: yes, as a last resort → FR-026, OPEN-003 |
| 2026-12-25 | What manual orders may a dispatcher give? | slow to a speed, stop, hold | assumed: slow, stop, hold → FR-027 |
| 2026-12-25 | Who may release a stop? | only the controlling dispatcher, once no conflict remains | assumed: controlling dispatcher only → FR-028 |
| 2026-12-25 | What if a train stops reporting? | treat it as occupying its last section plus braking distance | assumed: fail safe → FR-029 |
| 2026-12-25 | Time budget: how often does prediction run, and how long may a cycle take? | every cycle within 1 s of the positions used | assumed: 1 s → NFR-004, OPEN-012 |
| 2026-12-25 | How early must a warning come at 250 mph? | a look-ahead set by the safety standard | assumed: set by the standard → NFR-005, OPEN-001 |
| 2026-12-25 | Must every warning and order be kept? | yes, with time, trains, positions and who | assumed: yes → FR-030 |
| 2026-12-25 | Can a manual order be withdrawn by the dispatcher who gave it? | yes, as a release, once no conflict remains | assumed: yes → FR-028 |
