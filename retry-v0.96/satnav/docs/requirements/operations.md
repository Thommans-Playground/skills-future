# Operations

Lets operators run the system around the clock with as little routine work as possible: alerts that reach the right
person, automatic operation they can take over, ground sites that keep their power and links, and a standby control
centre that can take over.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-028 | The system shall raise an alert to the operator on duty for each event that needs a person. | Must | Draft | REQ-002 |
| FR-029 | If an alert is not acknowledged within its time limit, then the system shall escalate it to the supervisor on duty. | Must | Draft | REQ-002 |
| FR-030 | While a satellite is in automatic mode, the system shall carry out its routine operations without an operator (OPEN-005). | Must | Draft | REQ-002 |
| FR-031 | The system shall let an operator put a satellite in manual mode, which stops automatic commanding of that satellite until an operator returns it to automatic mode. | Must | Draft | REQ-002 |
| FR-032 | The system shall record every command, upload and operator decision with who made it, when and why. | Must | Draft | REQ-002 |
| FR-033 | If purchased power to a ground site fails, then the system shall supply the site's critical equipment from its own backup power without interruption. | Must | Draft | REQ-006 |
| FR-034 | When purchased power to a ground site has been stable for a set time, the system shall return the site to purchased power. | Must | Draft | REQ-006 |
| FR-035 | If a ground site's backup fuel falls below its reserve, then the system shall alert the operator on duty. | Must | Draft | REQ-006 |
| FR-036 | If a communications link between ground sites or to a satellite fails, then the system shall move its traffic to the link's backup path. | Must | Draft | REQ-007 |
| FR-037 | When a failed primary link is restored and stable, the system shall move its traffic back to it. | Must | Draft | REQ-007 |
| FR-038 | The system shall keep the standby control centre's operational data in step with the prime control centre's. | Must | Draft | REQ-008 |
| FR-039 | When a supervisor at the standby control centre takes over, the system shall give that centre control of the satellites and ground sites. | Must | Draft | REQ-008 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-023 | Alert delivery | An alert reaches the operator on duty within 5 s of its event; unacknowledged after 5 minutes it is escalated (assumed) | injected events: 100, all shown within 5 s | Must | Draft | REQ-002, CTX-004 |
| NFR-024 | Power switchover | Critical equipment sees no interruption when purchased power fails; backup generation carries the load within 60 s (assumed) | site power-cut test | Must | Draft | REQ-006, CTX-007 |
| NFR-025 | Link failover | Traffic moves to the backup path within 30 s of a link failing (assumed) | link-cut test on each link | Must | Draft | REQ-007, CTX-008 |
| NFR-026 | Control takeover | The standby control centre has control within 1 hour of a supervisor starting the takeover (assumed) | takeover rehearsal twice a year | Must | Draft | REQ-008, CTX-005 |

## Requests

### REQ-002: Operate around the clock, largely automated

Asked by the customer, 2026-12-25. From the brief, What the system must do and Quality targets; [note](../notes/2026-12-25-satnav-brief.md).

> The system is operated 24 hours a day by operators, who are outside the system: the system serves them. Operation is
> extensively automated, to keep operating costs down.

**Story:** As an operator, I want the system to run itself as far as possible and call on me only when needed, so that
it stays in service day and night at a low operating cost.

### REQ-006: Power for the ground-based parts

Asked by the customer, 2026-12-25. From the brief, Users and outside systems; [note](../notes/2026-12-25-satnav-brief.md).

> A purchased power service is the primary supply; the system can generate its own power as a backup for its
> ground-based parts. Power interfaces follow the existing standards for that service.

**Story:** As an operator, I want the ground-based parts to keep running when the purchased power fails, so that the
service does not stop.

### REQ-007: Communications between the system's parts

Asked by the customer, 2026-12-25. From the brief, Users and outside systems and Constraints; [note](../notes/2026-12-25-satnav-brief.md).

> Purchased communications services are primary in some cases and a backup to the system's own communications in
> others. Communications interfaces follow the existing standards. The atmosphere and space carry communications
> between ground-based and space-based assets; their state affects quality and their use is regulated.

**Story:** As an operator, I want the ground and space parts to stay in touch when one link fails, so that I can keep
control of the satellites and keep their broadcast up to date.

## Out of scope

- Staffing and shift rosters themselves: the system reads who is on duty, it does not plan shifts.

## Open questions

- OPEN-003: failure and exception handling
- OPEN-005: what the system may decide without an operator

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who starts and stops automatic operation, and who is told when something fails? | operators switch a satellite between automatic and manual; the operator on duty is told, then the supervisor | assumed: as recommended → FR-031 |
| 2026-12-25 | Who keeps the logs, and for how long? | the system, for the life of the system | assumed: as recommended → NFR-017 |
| 2026-12-25 | Who backs up and restores the operational data? | the system, continuously, to the standby control centre | assumed: as recommended → FR-038 |
| 2026-12-25 | How quickly must a failed link be replaced by its backup? | 30 s, a suggestion | assumed: 30 s → NFR-025 |
