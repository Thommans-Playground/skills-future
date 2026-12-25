# Traffic monitoring

Know where every train is, see all the traffic in a region, keep one dispatcher in control of each region, and hand trains to and from neighbouring operators.

```mermaid
flowchart LR
  GPS["Navstar GPS"] -- "fixes" --> P["Train position"]
  OB["Onboard odometry"] -- "distance, speed" --> P
  WS["Wayside detectors"] -- "detections" --> P
  P --> V["Regional display"]
  D["Dispatcher"] -- "watches, closes sections, hands over control" --> V
  D -- "offers, accepts trains" --> NB["Neighbouring operator"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-012 | The system shall determine each train's position and speed by combining Navstar GPS fixes with its own sources: the train's odometry and the wayside detectors it passes. | Must | Approved | REQ-003 |
| FR-013 | If a train's GPS fixes are lost, then the system shall go on determining its position from its own sources and mark the position as degraded, with its estimated accuracy. | Must | Approved | REQ-003 |
| FR-014 | The system shall show the dispatcher controlling a region every train in it on one live display, with each train's identity, position, speed, route and lateness against its planned times. | Must | Approved | REQ-004 |
| FR-015 | When a train runs later or earlier than its route's planned times by more than the region's set margin, the system shall alert the dispatcher controlling the region. | Should | Approved | REQ-004 |
| FR-016 | The system shall show on the regional display the state of each track section: free, occupied, set for a route, or out of service. | Must | Approved | REQ-004 |
| FR-017 | The system shall let the dispatcher controlling a region take a track section out of service with a reason, and return it to service. | Should | Approved | REQ-012 |
| FR-018 | When a track section is taken out of service, the system shall list for the dispatcher every train whose route crosses it. | Should | Approved | REQ-012 |
| FR-019 | When a train is due at the boundary with a neighbouring operator, the system shall offer it to that operator's traffic management system with its identity, consist, boundary point and expected time. | Should | Approved | REQ-005 |
| FR-020 | When a neighbouring operator offers a train, the system shall show the offer to the dispatcher controlling the entry region, who accepts it or refuses it with a reason. | Should | Approved | REQ-005 |
| FR-021 | When a handed-over train passes the boundary point, the system shall move responsibility for it to the receiving side and record the time. | Should | Approved | REQ-005 |
| FR-022 | The system shall let the dispatcher controlling a region hand its control to another dispatcher, control moving only once the other accepts. | Should | Approved | REQ-013 |
| FR-023 | The system shall keep exactly one controlling dispatcher for each region at any time, and refuse routes, orders and section changes in that region from any other dispatcher. | Must | Approved | REQ-013 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-002 | Time budget (position) | Each running train's position and speed are recomputed and reach the ground at least once every second (rate assumed, OPEN-012) | timestamps in the tracking log over a test run | Must | Approved | REQ-003, CTX-002 |
| NFR-003 | Freshness (display) | 95% of positions on the regional display are less than 2 s old when shown (assumed, OPEN-012) | measure display age in a load test at peak | Must | Approved | REQ-004, REQ-010, CTX-007 |

## Requests

### REQ-003: Track every train

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Track where every train is, using the system's own resources and the Navstar GPS satellite service.

**Story:** As a dispatcher (assumed), I want to know where every train is and how fast it is going, so that I can route and protect trains from an accurate picture.

### REQ-004: Monitor regional traffic

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Monitor all train traffic within a region.

**Story:** As a dispatcher (assumed), I want to see all the traffic in my region at once, so that I notice trouble while there is still time to act.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| The brief's vision speaks of "monitoring of every element of the rail system": track, switches and signals, not only trains | the brief | adopted | AC-002-01 |
| A train 3 minutes late on a region whose margin is 2 minutes raises an alert; 1 minute late does not | us | adopted | AC-002-03 |
| Two dispatchers try to route in one region at once: the one not in control is refused | us | adopted | AC-007-05 |

### REQ-005: Interoperate with neighbouring operators

Asked by the customer, in the inception brief (a quality). From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Interoperate with the traffic management systems of neighbouring operators at the system's boundary.

**Story:** As a dispatcher (assumed), I want trains to pass to and from neighbouring operators' networks with their details exchanged, so that a train crossing the boundary is never unknown to either side.

### REQ-012: Take track out of service

Asked in the [product plan](../product/plan.md) as a new story (assumed from the brief's "monitoring of every element of the rail system").

> Take a track section out of service and back, so that routes and protection know which track is closed.

**Story:** As a dispatcher (assumed), I want to close a section for works or an obstruction and reopen it, so that no train is routed onto closed track (assumed).

### REQ-013: Hand over control of a region

Asked in the [product plan](../product/plan.md) as a new story (assumed: shifts change in a control centre).

> Hand a region's control from one dispatcher to another, with exactly one in control at any time.

**Story:** As a dispatcher (assumed), I want to hand my region to the next dispatcher at the end of my shift, so that someone is always in control and never two at once (assumed).

## Out of scope

- Monitoring station equipment, lifts and passenger information: not asked for.

## Open questions

- OPEN-007: how many trains, regions and dispatchers
- OPEN-008: which neighbouring operators, and what they exchange
- OPEN-010: whether GPS plus own sources reach 10 yards at 250 mph and in tunnels
- OPEN-012: the rates of the time budget (position, display, prediction, sensors)

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Which own resources besides GPS give position? | the train's odometry and the wayside detectors | assumed: odometry and wayside detectors → FR-012 |
| 2026-12-25 | What when GPS is lost (tunnels)? | carry on from own sources and mark the position degraded | assumed: carry on, marked degraded → FR-013 |
| 2026-12-25 | Time budget: how often is each train's position recomputed and sent to the ground? | at least once a second | assumed: once a second → NFR-002, OPEN-012 |
| 2026-12-25 | How old may a position on the display be? | under 2 s for 95% | assumed: under 2 s → NFR-003 |
| 2026-12-25 | Does "every element of the rail system" include track state? | yes: track sections and their state | assumed: yes → FR-016, example |
| 2026-12-25 | Who sets the lateness margin? | a margin per region, set by the system operator | assumed: per region → FR-015, example |
| 2026-12-25 | Can a section be closed and reopened? | yes, by the controlling dispatcher, with a reason | assumed: yes → FR-017, FR-018 |
| 2026-12-25 | Roles: can one dispatcher control two regions; can two control one? | one may hold several regions; a region has exactly one controller | assumed: one may hold several, one per region → FR-023 |
| 2026-12-25 | Delegation: can a dispatcher act for another? | only by handing over control, which the other accepts | assumed: by handover only → FR-022 |
| 2026-12-25 | Can a train offer from a neighbour be refused? | yes, with a reason | assumed: yes → FR-020 |
| 2026-12-25 | Can a dispatcher hide or reorder trains on the display? | out: the display shows every train | assumed: out → left out, every train is always shown |

