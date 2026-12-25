# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file, `docs/requirements/<capability>.md`.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-009 | Safety | Every function that can cause or prevent a collision (route checks, interlocking requests, prediction, automatic stop, orders, release) meets the safety integrity level the applicable standard sets (OPEN-001) | a hazard log with each hazard mitigated to its level, reviewed by an independent safety assessor | Must | REQ-010: carry passengers and cargo safely; CTX-009 | Approved |
| NFR-010 | Availability | Each capability is available 99.99% of the minutes in a year: at most about 53 minutes unavailable | availability measured by monitoring over a year; failover drills | Must | REQ-010; CTX-001 | Approved |
| NFR-011 | Redundancy | No single failure of a node, link or power supply takes away any capability | fault injection: fail each part in turn under load and see every capability still answer | Must | REQ-010: complete functional redundancy; CTX-001 | Approved |
| NFR-012 | Position accuracy | 95% of the positions the system reports are within 10 yards of the train's true position (confidence assumed, OPEN-006) | test runs against surveyed reference points, including tunnels | Must | REQ-010; CTX-002, CTX-003; OPEN-010 | Approved |
| NFR-013 | Speed accuracy | 95% of the speeds the system reports are within 1.5 mph of the train's true speed (confidence assumed, OPEN-006) | test runs against a reference speed | Must | REQ-010; CTX-002 | Approved |
| NFR-014 | Response to operators | 95% of operator inputs are answered within 1 s at the region's peak load (confidence assumed, OPEN-006) | load test at the region's peak (OPEN-007) | Must | REQ-010; CTX-007 | Approved |
| NFR-015 | Reuse of equipment | Every existing onboard and wayside device type in service connects through an adapter, with no change to the device | an interface test per device type on the integration rig | Must | REQ-010; CTX-004 | Approved |
| NFR-016 | Evolution | Adding or replacing a device type, or a neighbour's exchange, changes only its adapter | the layer check and the change history of each such change | Must | REQ-010: maintained and evolved; CTX-012 | Approved |
| NFR-017 | Security (integrity) | Every command sent to a train or a wayside device, and every exchange with a neighbour, is authenticated and protected against change; one that fails the check is refused and logged | tests that send forged and altered commands and see them refused and logged | Must | CTX-008: security 3; CTX-011 | Approved |
| NFR-018 | Accountability | Every operator action is logged with who, what and when, and no one can change or remove a log entry | tests that try to alter the log; a review of the log after a test day | Must | CTX-008: obligations 3; CTX-009 | Approved |

## Requests

### REQ-010: Qualities every function must meet

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Transport passengers and cargo safely. Support train speeds up to 250 mph. Availability of 99.99%, with complete functional redundancy of all capabilities. Train position accurate to within 10 yards and speed to within 1.5 mph. Respond to operator input within 1 second. Reuse, and stay compatible with, existing equipment as far as possible. Be designed from the outset to be maintained and to evolve.

**Story:** As the railway operator (assumed), I want every function to be safe, always available, accurate and quick, and able to absorb new hardware, so that the system can be trusted with trains for many years.

## Open questions

- OPEN-001: which national and industry standards apply
- OPEN-004: off-the-shelf parts against 99.99% and full redundancy
- OPEN-005: 250 mph against existing equipment
- OPEN-006: confidence and scope of the accuracy and response figures
