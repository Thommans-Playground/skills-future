# Onboard monitoring

Watch the systems on board each train, predict their failure against the journey ahead, and keep the maintenance record.

```mermaid
flowchart LR
  OB["Onboard sensors"] -- "readings" --> M["Unit health"]
  M -- "alarm" --> TE["Train engineer"]
  M -- "alarm, prediction" --> D["Dispatcher"]
  M -- "prediction" --> MC["Maintenance crew"]
  MC -- "records work" --> R["Maintenance record"]
  R --> M
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-031 | The system shall read the sensors of each monitored unit on every running train at that unit's set rate. | Must | Approved | REQ-007, CTX-004 |
| FR-032 | When a reading leaves its unit's safe range, the system shall alarm the train engineer in the cab and report the alarm to the dispatcher controlling the train's region. | Must | Approved | REQ-007, CTX-004 |
| FR-033 | The system shall send each train's onboard readings and alarms to the ground and keep them as the unit's history. | Should | Approved | REQ-007 |
| FR-034 | The system shall estimate, for each monitored unit on a running train, the likelihood that it fails before the end of the train's planned journey, from its readings since its last maintenance and the route ahead. | Should | Approved | REQ-008 |
| FR-035 | When a unit's likelihood of failing passes the set threshold, the system shall alert the dispatcher and the maintenance crew, naming the train, the unit, the likelihood and the nearest depot on or near the route. | Should | Approved | REQ-008 |
| FR-036 | The system shall let a maintenance crew member record maintenance performed on a train: the unit, the work done, the parts replaced, who did it and when. | Should | Approved | REQ-009 |
| FR-037 | The system shall let a maintenance crew member correct a maintenance record only by adding a correction that names the record it corrects. | Should | Approved | REQ-009 |
| FR-038 | The system shall show a train's maintenance history with its alarms, newest first. | Should | Approved | REQ-009 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-006 | Time budget (sensors) | Each monitored unit is read at least once a second, and an out-of-range alarm reaches the cab within 1 s of the reading (assumed, OPEN-012) | timestamps from sensor to cab on a test train | Must | Approved | REQ-007, CTX-004 |

## Requests

### REQ-007: Monitor onboard systems

Asked by the customer, in the inception brief: one of the two primary functions. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Monitor the systems on board trains.

**Story:** As a train engineer (assumed), I want the train's own systems watched for me, so that I hear of a fault before it becomes dangerous.

### REQ-008: Predict onboard failures

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Predict the likelihood that onboard equipment will fail, relative to the train's planned journey.

**Story:** As a dispatcher (assumed), I want to know whether a train's equipment is likely to fail before it reaches the end of its journey, so that it can be repaired or rerouted before it breaks down on the line.

### REQ-009: Record maintenance

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Record the maintenance performed on trains.

**Story:** As a maintenance crew member (assumed), I want to record the work I do on a train, so that its history is known and failure predictions start from its true condition (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A wheel bearing runs at 95 °C against a safe range up to 90 °C: the engineer hears the alarm and the dispatcher sees it | us | adopted | AC-011-02 |
| A brake unit replaced yesterday starts its prediction from the replacement, not from its old readings | us | adopted | AC-011-04, AC-012-03 |
| A record names the wrong unit: the crew adds a correction; the original stays | us | adopted | AC-012-04 |

## Out of scope

- Deleting a maintenance record: records are corrected, never removed.
- Planning maintenance work and stock of parts: not asked for.

## Open questions

- OPEN-013: which onboard units are monitored, their sensors and safe ranges
- OPEN-014: how accurate a failure prediction must be before anyone acts on it, and the threshold
- OPEN-015: how long readings, alarms and maintenance records are kept

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Which onboard units are monitored? | unknown until the fleet is known | assumed: unknown → OPEN-013 |
| 2026-12-25 | Time budget: how often is each unit read, and how fast must an alarm reach the cab? | once a second, alarm within 1 s | assumed: once a second, 1 s → NFR-006, OPEN-012 |
| 2026-12-25 | Who hears an alarm? | the engineer in the cab and the controlling dispatcher | assumed: both → FR-032 |
| 2026-12-25 | Who hears a failure prediction? | the dispatcher and the maintenance crew | assumed: both → FR-035 |
| 2026-12-25 | Can a maintenance record be changed or deleted? | corrected by a new record only; never deleted | assumed: correct by adding, never delete → FR-037 |
| 2026-12-25 | Does maintenance reset a unit's prediction? | yes, it starts from the last maintenance | assumed: yes → FR-034 |
| 2026-12-25 | How long are readings and records kept? | as the standards require | assumed: unknown → OPEN-015 |
| 2026-12-25 | How good must a prediction be? | set with the customer from a period of real records | assumed: unknown → OPEN-014 |
