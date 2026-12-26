---
uid: 01a2afe6-55fb-708d-9b31-37894f4c9064
type: note
date: 2026-12-26
with: [customer (railway operator)]
about: The customer's brief for an automated train traffic management system, filed as requests
---

# Train traffic management: the customer's brief

The brief came in as a document in the inbox, undated, so it is dated the day it was filed. It is now kept, unchanged,
outside git at `docs/inbox/filed/2026-12-26-train-traffic-brief.md`.

## As restated

**Vision (context)**

- Railways carry many passengers and much freight, in cities and across borders, and must stay profitable.
- The operator must balance cost against safety, and more traffic against efficient, predictable scheduling.
- Wanted: an automated train traffic management system, with computer-assisted routing of trains and monitoring of
  every element of the rail system.
- Goals: lower operating costs and better use of resources; improved safety comes as an integral by-product.

**What the system must do (asks)**

1. Route trains, with the computer's help. → REQ-001
2. Monitor the systems on board trains. → REQ-002
3. Plan the traffic of a region over a period of time, to guide how each train's route is drawn up. → REQ-003
4. Predict how likely onboard equipment is to fail, relative to the train's planned journey. → REQ-004
5. Track where every train is, using the system's own resources and the Navstar GPS satellite service. → REQ-005
6. Monitor all train traffic within a region. → REQ-006
7. Help avoid collisions, both automatically and by a person's manual intervention. → REQ-007
8. Record the maintenance performed on trains. → REQ-008

**Qualities required (asks)**

9. Transport passengers and cargo safely. → REQ-009
10. Support train speeds up to 250 mph. → REQ-010
11. Interoperate with the traffic management systems of neighbouring operators at the system's boundary. → REQ-011
12. Reuse, and stay compatible with, existing equipment as far as possible. → REQ-012
13. Be available 99.99% of the time, with complete functional redundancy of every capability. → REQ-013
14. Know a train's position to within 10 yards and its speed to within 1.5 mph. → REQ-014
15. Respond to an operator's input within 1 second. → REQ-015
16. Be designed from the outset to be maintained and to evolve. → REQ-016

**Constraints (context)**

- Meet national government and industry standards.
- Use commercial off-the-shelf hardware and software as far as possible.
- Build on existing standards for communications, graphics, networking and sensors; do not pioneer new technology.

**Context and expectations (context)**

- A very large, safety-critical system, running on many cooperating computers spread over a wide area.
- Development may take several years, with a central architecture and integration group, and much of the work
  subcontracted to separate teams.
- The requirements are incomplete, somewhat vague and will change; the hardware will also change during development.
- So the customer expects iterative, incremental delivery and an architecture that can absorb new hardware and changing
  requirements.

## To check

Most serious first. Nothing is settled yet: each point worth chasing is an open item.

| Point | The words | Why it matters | Kind | Open item |
|---|---|---|---|---|
| Position age at speed | "position accurate to within 10 yards"; "speeds up to 250 mph"; "respond within 1 second" | At 250 mph a train covers about 122 yards a second, so a position 1 s old is already twelve times the accuracy asked for | possible | OPEN-003 |
| Automatic against manual | "help avoid collisions, both automatically and by manual intervention" | Nothing says which wins when the two disagree, or who may intervene | certain gap | OPEN-004 |
| Who uses it | the brief names no user | Routing, planning, monitoring and maintenance each need a person; none is named | gap | OPEN-008 |
| Which standards | "national government and industry standards" | Safety certification shapes everything; none is named | vague | OPEN-001 |
| Own resources | "the system's own resources and the Navstar GPS" | What else locates a train (trackside sensors, odometry) and what happens without GPS (tunnels) is not said | vague | OPEN-002 |
| Neighbours | "interoperate with neighbouring operators" | Which operators, and over which interface, is not said | vague | OPEN-005 |
| Existing equipment | "reuse existing equipment as far as possible" | Which equipment is not said | vague | OPEN-006 |
| How big | "very large", "a region" | No count of trains, regions, track or operators, so no load can be worked out | gap | OPEN-007 |
| Availability | "99.99% … complete functional redundancy" | Over what period, per region or overall, and whether planned maintenance counts, is not said | vague | OPEN-009 |
| Traffic plan | "planning traffic for a region over a period of time" | The period and what the plan holds (a timetable, paths, slots) are not said | vague | OPEN-010 |
| Failure prediction | "predicting the likelihood that onboard equipment will fail" | Which equipment, from what data, and what is done with a prediction are not said | vague | OPEN-011 |
| Project setting | "safety-critical" | VBench's project criticality is unset, so it reads as a proof of concept; only the customer can set it | gap | OPEN-012 |

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Route trains | ask | [REQ-001](../requirements/train-routing.md#req-001-route-trains) | nothing found | product-discover, requirements | |
| Monitor onboard systems | ask | [REQ-002](../requirements/train-health.md#req-002-monitor-onboard-systems) | nothing found | product-discover, requirements | |
| Plan regional traffic | ask | [REQ-003](../requirements/train-routing.md#req-003-plan-regional-traffic) | nothing found | product-discover, requirements | |
| Predict equipment failure | ask | [REQ-004](../requirements/train-health.md#req-004-predict-onboard-equipment-failure) | nothing found | product-discover, requirements | |
| Track train location | ask | [REQ-005](../requirements/train-tracking.md#req-005-track-every-train) | nothing found | product-discover, requirements | |
| Monitor regional traffic | ask | [REQ-006](../requirements/train-tracking.md#req-006-monitor-regional-traffic) | nothing found | product-discover, requirements | |
| Avoid collisions | ask | [REQ-007](../requirements/collision-avoidance.md#req-007-help-avoid-collisions) | nothing found | product-discover, requirements | |
| Record maintenance | ask | [REQ-008](../requirements/train-health.md#req-008-record-maintenance) | nothing found | product-discover, requirements | |
| Qualities 9 to 13, 15, 16 | ask | REQ-009 to REQ-013, REQ-015, REQ-016 in [system.md](../requirements/system.md) | nothing found | product-discover, requirements | |
| Position and speed accuracy | ask | [REQ-014](../requirements/train-tracking.md#req-014-position-and-speed-accuracy) | nothing found | product-discover, requirements | |
| Constraints, context | context | this note; for `context.md` | nothing found | requirements | |
| Open questions | open item | OPEN-001 to OPEN-012 in [open.md](../project/open.md) | nothing found | decide | |

## Asked

Nobody could be asked while this was filed; each answer below is the recommended one, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Effort for the first cut: depth and model? | depth L, model max | assumed: depth L, model max |
| 2026-12-26 | What is the inbox file, and where does it go? | the customer's message: a note, the file to docs/inbox/filed/ | assumed: the customer's message: a note, the file to docs/inbox/filed/ |
| 2026-12-26 | Name it | 2026-12-26-train-traffic-brief (undated, so today) | assumed: 2026-12-26-train-traffic-brief |
| 2026-12-26 | New capabilities: train routing, train tracking, collision avoidance, train health and maintenance, with qualities in system.md? | yes | assumed: yes |
| 2026-12-26 | The speaker's code? | UNK | assumed: UNK |
| 2026-12-26 | Web access for the domain look-up at depth L? | turn it on | assumed: go on without it |
| 2026-12-26 | Project type and criticality (the brief says safety-critical)? | leave unset; an open item for the customer | assumed: leave unset → OPEN-012 |
| 2026-12-26 | File the plan: 16 requests and 12 open items? | yes | assumed: yes |
