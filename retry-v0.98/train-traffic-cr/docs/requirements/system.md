# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file,
`docs/requirements/<capability>.md`.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-003 | Safety: fail-safe | No single failure of a computer, link, sensor or program of the system leads it to issue an unsafe command (a route onto a reserved section, or the release of a train's brakes during a threatened collision). | Hazard analysis, and fault-injection tests that fail each part in turn | Must | REQ-009; standards to be named (OPEN-001, CTX-005) | Approved |
| NFR-004 | Speed range | Tracking, routing and collision avoidance meet their own criteria for trains running at any speed from 0 to 250 mph. | Simulated runs across the speed range, at 250 mph at least | Must | REQ-010, CTX-002 | Approved |
| NFR-005 | Interoperability | A train crossing the boundary with a neighbouring operator is handed over with its identity, position, speed and route, in the format agreed with that operator, without a dispatcher retyping it. | Hand-over tests against each neighbour's interface (OPEN-005) | Should | REQ-011, CTX-010 | Approved |
| NFR-006 | Compatibility with existing equipment | Every item on the customer's list of equipment to keep works with the system without being replaced. | Integration tests with each listed item (OPEN-006) | Should | REQ-012, CTX-011 | Approved |
| NFR-007 | Availability | Every capability is available in 99.99% of the minutes of a year. | Uptime per capability from monitoring over the year (OPEN-009) | Must | REQ-013, CTX-001 | Approved |
| NFR-008 | Redundancy | When any one computer or communications link fails, every capability goes on working. | Fail-over drills that take down each computer and link in turn | Must | REQ-013, CTX-001 | Approved |
| NFR-009 | Response to an operator | Every operator input is answered within 1 second, at the peak load in [load](load.md). | Load test at peak, timing each input to its answer | Must | REQ-015, CTX-003 | Approved |
| NFR-010 | Ease of change | Replacing a kind of hardware (a sensor, a radio, a computer) with another changes only the adapter that talks to it, not the core of any context. | Architecture review and the layer check, at each hardware change | Must | REQ-016, CTX-008 | Approved |
| NFR-012 | Safety: payroll kept apart | No failure, overload, fault or change of payroll stops, slows or changes any routing, tracking, monitoring, collision-avoidance or train-health function: payroll shares no store, event channel, process or computer with them, and nothing in them waits on payroll. | Fault-injection and load tests that stop, crash and overload payroll while NFR-009 and NFR-011 are measured; architecture review of every connection | Must | REQ-019, CTX-013 | Draft |

## Requests

### REQ-009: Safe transport

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 9.

> Transport passengers and cargo safely.

**Story:** As the railway operator, I want the system to keep passengers and cargo safe, so that improved safety comes
as a by-product of automation.

### REQ-010: High speed

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 10.

> Support train speeds up to 250 mph.

**Story:** As the railway operator, I want the system to handle trains running at up to 250 mph, so that high-speed
lines can be run by it.

### REQ-011: Interoperate with neighbours

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 11.

> Interoperate with the traffic management systems of neighbouring operators at the system's boundary.

**Story:** As the railway operator, I want the system to exchange traffic with neighbouring operators' systems, so that
trains cross the boundary without a break.

### REQ-012: Reuse existing equipment

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 12.

> Reuse, and stay compatible with, existing equipment as far as possible.

**Story:** As the railway operator, I want the system to work with the equipment we already have, so that we do not pay
to replace it.

### REQ-013: Availability and redundancy

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 13.

> Be available 99.99% of the time, with complete functional redundancy of all capabilities.

**Story:** As the railway operator, I want the system always there, with every capability backed up, so that traffic
never stops because the system failed.

### REQ-015: Respond within a second

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 15.

> Respond to an operator's input within 1 second.

**Story:** As a dispatcher **(assumed)**, I want the system to respond to me within a second, so that I can act in time.

### REQ-016: Built to be maintained and to evolve

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 16.

> Be designed from the outset to be maintained and to evolve.

**Story:** As the railway operator, I want a system that can absorb new hardware and changed requirements, so that it
keeps serving through years of change.

### REQ-019: Payroll never in the way of safe running

Asked by the customer (railway operator), 2026-12-26. From the [change request](../notes/2026-12-26-payroll-change-request.md), item 6. Added by [CR-001](../changes/CR-001-payroll.md).

> Payroll must never get in the way of running the trains safely.

**Story:** As the railway operator, I want payroll kept apart from running the trains, so that nothing about pay can
delay or upset routing, tracking or collision avoidance.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Over what period is 99.99% measured? | a year, per capability | assumed: a year, per capability → NFR-007, OPEN-009 |
| 2026-12-26 | What does "safely" mean for the system itself? | no single failure leads to an unsafe command | assumed: fail-safe against any single failure → NFR-003, OPEN-001 |
| 2026-12-26 | Is "complete functional redundancy" any one failure, or several at once? | any one computer or link | assumed: any one computer or link → NFR-008 |
| 2026-12-26 | What does "never get in the way" mean for payroll? | nothing shared with the traffic functions, so no payroll failure or load can reach them | assumed: nothing shared → NFR-012 |
| 2026-12-26 | Do NFR-007, NFR-008 and NFR-009 now bind payroll too? | yes, as written, until the customer says otherwise | assumed: yes, as written → OPEN-026 |

## Open questions

- OPEN-001: which standards apply
- OPEN-005: which neighbours, over which interface
- OPEN-006: which equipment must be reused
- OPEN-009: how availability is measured
- OPEN-026: whether payroll needs 99.99%, full redundancy and 1 s answers
