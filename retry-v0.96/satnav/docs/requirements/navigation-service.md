# Navigation service

Lets anyone with a receiver know their position on the earth, whatever the place, time of day or weather: the
system works out where each satellite is and what its clock says, uploads that to the satellite, and watches the
broadcast so users are warned when it cannot be trusted.

```mermaid
flowchart LR
  MS["Monitoring stations measure"] --> C["System computes orbits and clocks"] --> UP["Uplink station uploads"] --> SAT["Satellite broadcasts"] --> U["User's receiver"]
  MS --> W["System watches the broadcast"] -- "out of limits" --> SAT
  W -- "needs a person" --> O["Operator"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall broadcast, from each operational satellite, a navigation signal carrying that satellite's current navigation message and the system time. | Must | Draft | REQ-001 |
| FR-002 | The system shall determine each satellite's orbit and clock offset from ranging measurements taken by the monitoring stations. | Must | Draft | REQ-001 |
| FR-003 | When an upload cycle is due, the system shall generate a new navigation message for each operational satellite. | Must | Draft | REQ-001 |
| FR-004 | The system shall check each new navigation message against monitoring data independent of the data it was computed from before it is uploaded. | Must | Draft | REQ-008 |
| FR-005 | The system shall upload each checked navigation message to its satellite before the message that satellite is broadcasting expires. | Must | Draft | REQ-001 |
| FR-006 | The system shall steer the system time to UTC and include the offset between them in the navigation message. | Must | Draft | REQ-001, CTX-017 |
| FR-007 | If the error of a satellite's broadcast signal exceeds the integrity threshold, then the system shall mark that satellite unusable in the broadcast. | Must | Draft | REQ-008 |
| FR-008 | When a satellite marked unusable after an integrity alert is back within the threshold, the system shall mark it usable only after a supervisor confirms. | Must | Draft | REQ-008 |
| FR-009 | The system shall publish a service notice to users before each planned outage of a satellite. | Could | Draft | REQ-012 |
| FR-010 | When a planned outage is called off or changed, the system shall update or cancel its service notice. | Could | Draft | REQ-012 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Time to alarm | Users' receivers see a satellite marked unusable within 10 s of its signal error exceeding the integrity threshold (assumed, OPEN-002) | injected signal faults in the test bed: 100 faults, all within 10 s | Must | Draft | REQ-008, CTX-009 |
| NFR-002 | Navigation message refresh | Each operational satellite receives a new navigation message at least every 3 hours (assumed, OPEN-007) | upload logs over 30 days: largest gap per satellite | Must | Draft | REQ-001, CTX-003 |
| NFR-003 | Computation time | Orbit and clock determination and message generation for the whole constellation finish within 15 minutes of an upload cycle starting (assumed, OPEN-007) | timed runs on a 30-satellite data set (CTX-003) | Must | Draft | REQ-001 |
| NFR-004 | Measurement rate | Each monitoring station delivers a ranging measurement for each satellite in view at least every 30 s (assumed, OPEN-007) | station data logs over 24 hours | Must | Draft | REQ-001, CTX-005 |
| NFR-005 | Signal accuracy | The error of the broadcast orbit and clock, as a range error, is at most 1 m for 95% of the time (assumed, OPEN-002) | monitoring-station comparison against precise orbits over 30 days | Must | Draft | REQ-008, CTX-009 |
| NFR-006 | Notice lead time | A service notice is published at least 48 hours before a planned outage starts (assumed) | notice log against outage start times | Could | Draft | REQ-012, CTX-001 |

## Requests

### REQ-001: Position anywhere, any time

Asked by the customer, 2026-12-25. From the brief, Vision and What the system must do; [note](../notes/2026-12-25-satnav-brief.md).

> Users anywhere on earth, at any time and in any weather, can get their position from what the system broadcasts,
> with a receiver. Users are military and civilian, on land, at sea and in the air. The service is for navigation of
> the most general use, not every possible need.

**Story:** As a user with a receiver, I want to know my position wherever I am, at any time and in any weather, so that
I can navigate on land, at sea or in the air.

#### Examples

Comparable systems named in the brief (GPS, GLONASS, Galileo); what they do is from memory, `unverified`.

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Each satellite broadcasts an almanac of the whole constellation, so a receiver finds satellites faster | GPS, unverified | later (assumed) | |
| A health flag in the message tells receivers not to use a satellite | GPS, unverified | adopted | FR-007, AC-001-06 |
| Notices to users announce planned outages ahead of time | GPS, unverified | new promise | FR-009, AC-008-14 |
| Signals on two or more frequencies let receivers remove the ionosphere's delay | GPS, Galileo, unverified | later | |
| An encrypted service for government users only | GPS, Galileo, unverified | later | |
| Signal authentication, so receivers can detect a fake signal | Galileo, unverified | later | |
| A search and rescue relay | Galileo, unverified | rejected: not navigation of most general use | |

### REQ-008: A service people can rely on

Asked by the customer, 2026-12-25. From the brief, Quality targets; [note](../notes/2026-12-25-satnav-brief.md).

> Reliability high enough to back adequate service guarantees; accuracy sufficient for current and future user needs;
> functional redundancy in critical system capabilities.

**Story:** As a user, I want the position service to be there and to be accurate whenever I need it, so that I can
depend on it **(assumed: including for safety-of-life uses such as aviation)**.

**Why:** the customer wants to offer service guarantees; no numbers are given yet (OPEN-002).

### REQ-012: Tell users about service changes

Asked by the product plan, 2026-12-25 (a story marked new); [product plan](../product/plan.md).

> Users are told ahead of time when a satellite will be out of service for planned work.

**Story:** As a user, I want to know ahead of time when a satellite will be out of service, so that I can plan around
a weaker service **(assumed)**.

## Out of scope

- How a receiver computes a position.
- Augmentation and high-accuracy services.

## Open questions

- OPEN-001: coverage area, and so the number of satellites
- OPEN-002: numeric reliability and accuracy targets
- OPEN-006: whether any service is restricted to some users
- OPEN-007: upload cycle and measurement timing

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long may the system take to warn users of a bad signal? | 10 s, a suggestion | assumed: 10 s → NFR-001 |
| 2026-12-25 | How often must each satellite get new navigation data? | at least every 3 hours, a suggestion | assumed: every 3 hours → NFR-002 |
| 2026-12-25 | Who may put a satellite back into use after an integrity alert? | a supervisor, after the system sees it back in limits | assumed: a supervisor → FR-008 |
| 2026-12-25 | Is an encrypted service for government users in? | later: the brief keeps to general use | assumed: later → OPEN-006 |
| 2026-12-25 | Can a service notice be changed or cancelled after it is published? | yes | assumed: yes → FR-010 |
