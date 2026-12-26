# Train health and maintenance

Watch the systems on board each train, predict failures against the journey ahead, and record maintenance.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-016 | The system shall receive readings from each in-service train's onboard systems. | Must | Approved | REQ-002 |
| FR-017 | If an onboard reading is outside its normal range, then the system shall alert the dispatcher of the train's region, naming the train, the onboard system and the reading. | Must | Approved | REQ-002 |
| FR-018 | The system shall show a dispatcher the latest reading of each onboard system of a train they choose. | Must | Approved | REQ-002 |
| FR-019 | The system shall estimate, for each train with an issued route, the likelihood that each of its onboard systems will fail before the train reaches the end of that route. | Should | Approved | REQ-004 |
| FR-020 | When an estimated likelihood of failure rises above the threshold set for that kind of onboard system, the system shall alert the dispatcher of the train's region. | Should | Approved | REQ-004 |
| FR-021 | The system shall record each maintenance job performed on a train: the train, the onboard system, the work done, who did it and when. | Should | Approved | REQ-008 |
| FR-022 | The system shall show a train's maintenance history, newest first, filtered by onboard system when asked. | Should | Approved | REQ-008 |

## Non-functional requirements

None of this capability's own: response time and availability are in [system.md](system.md).

## Requests

### REQ-002: Monitor onboard systems

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 2.

> Monitor the systems on board trains: one of the system's two primary functions.

**Story:** As a dispatcher **(assumed)**, I want to see the state of each train's onboard systems, so that a fault is
known before it puts the train or its journey at risk.

### REQ-004: Predict onboard equipment failure

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 4.

> Predict the likelihood that a train's onboard equipment will fail, relative to the train's planned journey.

**Story:** As a dispatcher **(assumed)**, I want to know how likely a train's equipment is to fail before its journey
ends, so that I can act before it fails on the line.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A brake sensor reading drifts upward over a journey | us | | |
| A train has just had its brakes overhauled | us | | |

### REQ-008: Record maintenance

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 8.

> Record the maintenance performed on trains.

**Story:** As a maintenance engineer **(assumed)**, I want to record the maintenance done on each train, so that its
history is known when its health is judged **(assumed)**.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Who records maintenance? | a maintenance engineer | assumed: a maintenance engineer → FR-021, OPEN-008 |
| 2026-12-26 | Can maintenance history be found by onboard system? | yes | assumed: yes → FR-022 |
| 2026-12-26 | What is done with a prediction? | the dispatcher is alerted above a threshold | assumed: alert above a threshold → FR-020, OPEN-011 |
| 2026-12-26 | Can a maintenance record be corrected or removed? | corrected by a new record; never removed | assumed: corrected by a new record, never removed → left out: an example for the criteria |

## Open questions

- OPEN-011: which equipment, from what data, and what is done with a prediction
