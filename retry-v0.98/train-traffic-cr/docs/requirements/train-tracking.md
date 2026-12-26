# Train tracking

Know where every train is and how fast it goes, and watch all the traffic in a region.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-007 | The system shall determine each train's position and speed by combining Navstar GPS readings with readings from the system's own location sensors. | Must | Approved | REQ-005 |
| FR-008 | If a train's GPS readings are unavailable, then the system shall go on determining its position and speed from the system's own location sensors alone. | Must | Approved | REQ-005 |
| FR-009 | If no position has been determined for a train within its reporting interval, then the system shall mark the train's position as lost and alert the dispatcher of its region. | Must | Approved | REQ-005 |
| FR-010 | The system shall show a dispatcher every train in their region on a map of its track, with each train's position, speed and route. | Must | Approved | REQ-006 |
| FR-011 | When a train is further from its route's planned position than the region's tolerance, the system shall alert the dispatcher of its region. | Must | Approved | REQ-006 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Position accuracy | Every position determined for a train is within 10 yards of where the train really was at the time of the reading, at any speed from 0 to 250 mph. | Test runs against surveyed reference points, at speeds across the range | Must | Approved | REQ-014, CTX-012 |
| NFR-002 | Speed accuracy | Every speed determined for a train is within 1.5 mph of its true speed at the time of the reading, at any speed from 0 to 250 mph. | Test runs against a calibrated speed reference | Must | Approved | REQ-014, CTX-012 |

## Requests

### REQ-005: Track every train

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 5.

> Track where every train is, using the system's own resources and the Navstar GPS satellite service.

**Story:** As a dispatcher **(assumed)**, I want to know where every train is at any moment, so that routing, traffic
monitoring and collision avoidance work from true positions.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A train enters a tunnel and loses GPS | us | | |
| GPS and the train's own sensors disagree by more than 10 yards | us | | |
| A train stops reporting altogether | us | | |

### REQ-006: Monitor regional traffic

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 6.

> Monitor all train traffic within a region.

**Story:** As a dispatcher **(assumed)**, I want to see all the train traffic in my region, so that I can spot and act
on a problem as it builds.

### REQ-014: Position and speed accuracy

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 14.

> Know a train's position to within 10 yards and its speed to within 1.5 mph.

**Story:** As a dispatcher **(assumed)**, I want train positions and speeds I can rely on, so that the trains can be run
close together safely **(assumed)**.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | What happens when GPS cannot be read? | carry on from the system's own sensors | assumed: carry on from the system's own sensors → FR-008, OPEN-002 |
| 2026-12-26 | How often must each train's position be determined? | unknown until the customer says; an open item | assumed: unknown → OPEN-003 |
| 2026-12-26 | Is the 10 yards at the time of reading? | yes; the age at use is a separate question | assumed: yes → NFR-001, OPEN-003 |
| 2026-12-26 | Alert on a train off its plan, and by how much? | yes, past a tolerance set per region | assumed: yes, past a tolerance per region → FR-011, OPEN-013 |

## Open questions

- OPEN-002: what locates a train besides GPS, and what happens without it
- OPEN-003: the maximum age of a position at 250 mph
- OPEN-013: the tolerance before a train counts as off its plan
