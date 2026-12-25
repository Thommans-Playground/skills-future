---
id: UC-011
uid: 01a2ac4d-36e3-7cda-918a-4854bb830fc8
type: usecase
title: Watch onboard units' health
level: system-step
actor: none
secondary_actors: [OnboardComputer, Train engineer, Dispatcher, Maintenance crew]
contexts: [train-health, planning, network]
concepts: [MonitoredUnit, SensorReading, FailurePrediction, MaintenanceRecord, Train, TrainRoute, OnboardComputer, UnitAlarmRaised, FailureRiskRaised]
extends: 
needs: [UC-004]
requirement: [REQ-007, REQ-008]
realises: [FR-031, FR-032, FR-033, FR-034, FR-035, NFR-006]
status: approved
---

# UC-011: Watch onboard units' health

## Goal

Every monitored unit on a running train is read, an out-of-range reading is alarmed in the cab and to the dispatcher at once, and a likely failure before the journey's end is foreseen with the nearest depot.

**Trigger:** A sensor reading arrives from a train (each unit at its set rate), or a route is issued or a train moves on (RouteIssued, PositionUpdated), which calls for a new prediction. No actor starts it.

## Preconditions

- The train's monitored units are fitted and known (UC-012).
- The train's route ahead is known (UC-004); without one, prediction is skipped.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-011-analysis-class.puml) · [robustness](diagrams/uc-011-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `receiveReading(unitId, reading)` | 1-3, 3a | the unit is known | the reading is kept; out of range, the unit is Alarm, UnitAlarmRaised sent and the cab alarmed; back in range, the unit is Normal | AC-011-01, AC-011-02, AC-011-03 |
| `predictFailure(unitId)` | 4-5 | the train has a route | the unit's prediction is replaced; over the threshold, the unit is AtRisk and FailureRiskRaised sent with the nearest depot | AC-011-04, AC-011-05, AC-011-06 |

## Design

The classes that do the work, each in the core, a port or an adapter of the train-health hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-011-design-sequence.puml) · [design class diagram](diagrams/uc-011-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive readings and prediction triggers | WatchHealthService | application | controller | it is the use case |
| compare a reading with its safe range and change status | MonitoredUnit | domain | information expert | it holds its ranges and status |
| work out the likelihood of failure | FailurePredictor | domain | information expert | it holds the model (RULE-010) |
| know the route ahead and the depots on it | `planning.Routes` | port | indirection | planning owns routes |
| sound the alarm in the cab | `health.Cab` | port | protected variations | onboard protocol |
| take readings off the train | `onboard-link` | driving adapter | mechanism: device acquisition | decided once |
| keep units and readings | `health.UnitStore` | port | mechanism: keeping | decided once |
| publish UnitAlarmRaised and FailureRiskRaised | `health.Events` | port | mechanism: messaging | decided once |
| show alarms on the dispatcher's display | `console/dispatcher` | driving adapter | mechanism: live display | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-3 read, keep, compare | core | `health.ReportReading`, `health.UnitStore` | `onboard-link`, `store` |
| 3a alarm | core | `health.Cab`, `health.Events` | `onboard-link`, `messaging` |
| 4-5 predict, alert | core | `health.Predict`, `planning.Routes`, `health.Events` | `messaging`, `planning-client` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing: each reading is saved with its unit in one short transaction. |
| What else runs at the same time? | Readings for every unit of every train arrive every second; a reading and a prediction for the same unit may run at once: the unit's version orders them, and a prediction based on older readings is discarded. A maintenance record (UC-012) can land while a prediction runs: prediction restarts from the record. A route change (UC-005) re-triggers prediction. |
| How consistent is it? | One transaction per reading; the cab alarm is sent before the history is replicated, so the 1-second budget holds. |
| What if a part crashes mid-way? | Readings in flight are lost; the next reading, a second later, re-establishes the state. The standby holds history up to the last commit. |
| What does the actor see while waiting? | Engineer and dispatcher see the alarm; history follows. |
| What does it cost? | One reading per sensor per second per train; the count is unknown (OPEN-013). |
| Pattern and decision | Prediction is a model behind FailurePredictor, its accuracy open (OPEN-014). No ADR. |

## Main success scenario

1. The onboard computer sends a reading of each sensor of each monitored unit at the unit's set rate.
2. The system keeps the reading in the unit's history.
3. The system compares the reading with the unit's safe range: in range.
4. The system re-predicts the unit's likelihood of failing before the end of the train's planned journey, from its readings since its last maintenance and the route ahead (RULE-010).
5. The likelihood passes the threshold: the system marks the unit AtRisk, publishes FailureRiskRaised, and alerts the dispatcher controlling the train's region and the maintenance crew, naming the train, the unit, the likelihood and the nearest depot on or near the route.
6. The dispatcher decides what to do: route the train to the depot (UC-005), slow it (UC-009), or let it run.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-011-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [MonitoredUnit lifecycle](../../ontology/train-health/diagrams/monitored-unit-states.puml) · [this use case's view of MonitoredUnit](diagrams/uc-011-state.puml) · [cab modes](../UC-009-order-a-train/diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Reading arrives"] --> S2
  S2["2. Keep it"] --> S3
  S3["3. In range"] --> S4
  S4["4. Re-predict"] --> S5
  S5["5. Likely failure: alert with depot"] --> S6
  S6["6. Dispatcher decides"]
  S3 -- "3a. out of range" --> E3a["the system marks the unit Alarm, publishes UnitA…"]
  S1 -- "1a. readings stop" --> E1a["the system marks the unit's data missing on the …"]
  S4 -- "4a. no route" --> E4a["the system skips prediction and shows "no route:…"]
  S4 -- "4b. no maintenance record" --> E4b["the system predicts from all its readings and ma…"]
  S5 -- "5a. below threshold" --> E5a["nothing is alerted"]
```

## Extensions

- **3a.** The reading is out of its safe range: the system marks the unit Alarm, publishes UnitAlarmRaised, sounds the alarm in the cab within 1 second of the reading (the cab shows the unit and value in amber), and reports it to the dispatcher; the alarm stays listed until readings return to range, when the unit returns to Normal.
- **1a.** No reading from a unit for 3 times its read interval: the system marks the unit's data missing on the display and in the cab; prediction for it stops until readings return.
- **4a.** The train has no route: the system skips prediction and shows "no route: no prediction" for its units.
- **4b.** No maintenance record exists for the unit: the system predicts from all its readings and marks the prediction "no maintenance on record".
- **5a.** The likelihood is below the threshold: nothing is alerted; the latest prediction is shown in the unit's history.

### At any step

- **\*a.** A burst of readings arrives late after a radio gap: the system keeps them in order of their time, alarms only a reading not older than 1 second, and keeps the rest as history.

## Postconditions

- On success: each reading is kept; each out-of-range reading alarmed in the cab and to the dispatcher; each likely failure alerted with the nearest depot.
- On any failure: missing readings are shown as missing, never as normal.

## Business rules

- RULE-010: predict from the readings since the last maintenance.

## Acceptance criteria

In [UC-011.feature](UC-011.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A brake unit's temperature leaves its range at speed | REQ-007 | adopted | AC-011-02 |
| A bearing is likely to fail before the end of the journey: the depot at Cole is named | REQ-008 | adopted | AC-011-05 |

## Open questions

- OPEN-013: which units are monitored, their sensors and safe ranges
- OPEN-014: the prediction threshold and how accurate it must be
- OPEN-012: the 1-second alarm budget is assumed

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who is alerted of a likely failure? | the dispatcher and the maintenance crew | assumed: both |
| 2026-12-25 | Does the system reroute a train at risk by itself? | no: the dispatcher decides | assumed: no |
| 2026-12-25 | How long without readings before data is shown missing? | 3 read intervals | assumed: 3 intervals |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-011 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-011? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
