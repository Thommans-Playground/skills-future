# Collision avoidance

Help avoid collisions between trains, automatically and by a person's intervention.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-012 | The system shall detect a threatened collision whenever the positions, speeds and routes of two trains would bring them closer than their safe separation. | Must | Approved | REQ-007 |
| FR-013 | When a threatened collision is detected, the system shall alert the dispatchers of the regions the two trains are in and the drivers of both trains. | Must | Approved | REQ-007 |
| FR-014 | If a threatened collision is still unresolved when either train reaches its braking point, then the system shall command that train to brake to a stop. | Must | Approved | REQ-007 |
| FR-015 | While a threatened collision is unresolved, the system shall let a dispatcher order either train to stop. | Must | Approved | REQ-007 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-011 | Time to detect | A threatened collision is detected, and its alerts are raised, within 1 second of the positions that show it being determined. | Simulated converging trains at speeds up to 250 mph, timed from the reading to the alert | Must | Approved | REQ-007, CTX-003 |

## Requests

### REQ-007: Help avoid collisions

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 7.

> Help avoid collisions, both automatically and by manual intervention.

**Story:** As a dispatcher **(assumed)**, I want the system to warn of and act on a threatened collision, and let me
intervene, so that trains never collide.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Two trains head towards each other on single track | us | | |
| A faster train closes on a slower one ahead on the same track | us | | |
| Two trains converge on one junction | us | | |
| A train's position is lost while another train approaches it | us | | |

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | When automatic braking and a person disagree, which wins? | the automatic braking stands; a person may add a stop but not cancel one | assumed: the automatic braking stands → FR-014, OPEN-004 |
| 2026-12-26 | Who may intervene? | the dispatcher of either train's region | assumed: the dispatcher of either region → FR-015, OPEN-004 |
| 2026-12-26 | Who is told of a threatened collision? | both regions' dispatchers and both drivers | assumed: both dispatchers and both drivers → FR-013 |

## Open questions

- OPEN-004: which wins when automatic action and a person disagree, and who may intervene
