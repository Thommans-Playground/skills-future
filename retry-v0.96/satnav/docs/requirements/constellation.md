# Constellation

Lets operators get satellites into service, keep each in its orbital slot, deal with a satellite's anomaly, replace a
failed one within a week, and retire one at the end of its life.

```mermaid
flowchart LR
  ST["Spare on the ground"] --> L["Launch campaign"] --> P["Placed in its slot"] --> C["Checked out"] --> OP["Operational"]
  OP -- "anomaly" --> A["Recovered or failed"]
  A -- "failed" --> R["Replacement campaign"] --> L
  OP -- "drifting" --> K["Station-keeping manoeuvre"] --> OP
  OP -- "end of life" --> RT["Retired"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-011 | When a supervisor opens a launch campaign for a stored satellite and a vacant orbital slot, the system shall reserve the slot and start the campaign clock. | Must | Draft | REQ-003 |
| FR-012 | The system shall record each launch-preparation step completed for the campaign's satellite, against the campaign clock. | Must | Draft | REQ-003 |
| FR-013 | When the launch provider reports the satellite's separation, the system shall acquire the satellite's telemetry and take command of it. | Must | Draft | REQ-003 |
| FR-014 | The system shall plan and command the manoeuvres that bring a launched satellite into its orbital slot. | Must | Draft | REQ-003 |
| FR-015 | The system shall run the in-orbit checkout tests on a satellite in its slot and record each result. | Must | Draft | REQ-003 |
| FR-016 | When every checkout test has passed and a supervisor declares the satellite operational, the system shall begin broadcasting its navigation signal. | Must | Draft | REQ-003 |
| FR-017 | If a campaign clock passes its warning time before the satellite transmits, then the system shall alert the supervisor. | Must | Draft | REQ-003, REQ-004 |
| FR-018 | When a satellite's telemetry leaves its limits, the system shall raise an anomaly and mark the satellite unusable in the broadcast. | Must | Draft | REQ-002, REQ-008 |
| FR-019 | The system shall let an operator recover a satellite from an anomaly by command, returning it to use. | Must | Draft | REQ-002 |
| FR-020 | The system shall let a supervisor declare a satellite with an unrecoverable anomaly failed. | Must | Draft | REQ-004 |
| FR-021 | When a satellite is declared failed, the system shall propose its replacement: a spare satellite for the vacated orbital slot. | Must | Draft | REQ-004 |
| FR-022 | When a supervisor orders a replacement, the system shall open its launch campaign with a deadline one week after the failure. | Must | Draft | REQ-004 |
| FR-023 | The system shall predict, for each satellite, when it will drift outside its orbital slot's tolerance. | Should | Draft | REQ-010 |
| FR-024 | When a supervisor approves a station-keeping manoeuvre, the system shall mark the satellite unusable for the manoeuvre's window and command the burn. | Should | Draft | REQ-010 |
| FR-025 | When a supervisor retires a satellite, the system shall command it to its disposal orbit and passivate it. | Could | Draft | REQ-011 |
| FR-026 | When a satellite is retired or declared failed, the system shall release its orbital slot. | Must | Draft | REQ-004, REQ-011 |
| FR-027 | The system shall show operators the state of every satellite and every orbital slot. | Must | Draft | REQ-002 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-019 | Time to transmit | Under 168 hours from the start of launch preparation to the new satellite transmitting navigation information | timed rehearsal of a campaign; campaign clock records | Must | Draft | REQ-003, CTX-014 |
| NFR-020 | Time to replace | A replacement is operational within 7 days (168 hours) of the failure being declared (OPEN-004, OPEN-008) | timed replacement rehearsal; campaign records | Must | Draft | REQ-004, CTX-014 |
| NFR-021 | Telemetry handling | Each satellite's telemetry is read at least once a second and checked against its limits within 1 s of arrival (assumed, OPEN-007) | telemetry replay at full constellation rate | Must | Draft | REQ-002, CTX-003 |
| NFR-022 | Anomaly to unusable | A satellite with telemetry out of limits is marked unusable in the broadcast within 10 s (assumed, OPEN-002) | injected telemetry faults: 100, all within 10 s | Must | Draft | REQ-008, CTX-003 |

## Requests

### REQ-003: Put a satellite into service

Asked by the customer, 2026-12-25. From the brief, What the system must do and Quality targets; [note](../notes/2026-12-25-satnav-brief.md). Moved here from
the operations file when the requirements were shaped; its ID is unchanged.

> Operating includes getting a satellite into service: it is prepared, launched, placed in its correct orbit, checked
> out, and then begins transmitting position information to users. From the start of launch preparation to the new
> satellite transmitting navigation information takes less than 7 days (168 hours).

**Story:** As an operator, I want to take a satellite from launch preparation to transmitting in under a week, so that
the constellation can be built up and kept full.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| The launch is delayed by weather; the campaign clock keeps running | us | adopted (assumed) | AC-004-11 |
| The launch fails and the satellite is lost; the slot is released | us | adopted (assumed) | AC-004-12 |
| No telemetry comes after separation | us | adopted (assumed) | AC-004-13 |

### REQ-004: Replace a failed satellite within a week

Asked by the customer, 2026-12-25. From the brief, What the system must do; [note](../notes/2026-12-25-satnav-brief.md). Moved here from the maintenance file;
its ID is unchanged.

> When a satellite fails, the customer can launch a replacement and have it operational within a week of need.

**Story:** As an operator, I want a failed satellite replaced and operational within a week of need, so that users'
service is restored quickly.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| No spare satellite is in storage when one fails | us | adopted (assumed) | AC-007-06 |
| A spare already in orbit is moved into the vacated slot | us, unverified practice of comparable systems | later (assumed): needs a decision on in-orbit spares, OPEN-008 | |

### REQ-010: Keep a satellite in its slot

Asked by the product plan, 2026-12-25 (a story marked new); [product plan](../product/plan.md).

> A satellite that drifts out of its orbital slot is brought back by a manoeuvre.

**Story:** As an operator, I want each satellite kept in its slot, so that the constellation keeps its coverage
**(assumed)**.

### REQ-011: Retire a satellite at the end of its life

Asked by the product plan, 2026-12-25 (a story marked new); [product plan](../product/plan.md).

> A satellite at the end of its life is taken out of service and moved out of the way.

**Story:** As an operator, I want to retire a worn-out satellite safely, so that it leaves no debris in the
constellation's orbits and its slot can be reused **(assumed)**.

## Out of scope

- Building satellites and launch vehicles.

## Open questions

- OPEN-004: when the replacement week starts
- OPEN-008: spares and launch capacity on standby
- OPEN-010: satellite design life and when a satellite is retired

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does the replacement week run from the failure or from launch preparation? | from the failure being declared, the stricter reading | assumed: from the failure being declared → NFR-020 |
| 2026-12-25 | Who opens a campaign, declares a satellite operational or failed, approves manoeuvres and retires a satellite? | a supervisor | assumed: a supervisor → FR-011 |
| 2026-12-25 | Can an operator recover a satellite from an anomaly without a supervisor? | yes, by command; declaring failure needs a supervisor | assumed: yes → FR-019 |
| 2026-12-25 | Can a planned manoeuvre be changed or cancelled before it runs? | yes, until the burn is commanded | assumed: yes → FR-024 |
| 2026-12-25 | How often is telemetry read, and how fast checked? | once a second, checked within 1 s, a suggestion | assumed: as recommended → NFR-021 |
