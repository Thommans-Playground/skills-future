---
id: UC-001
uid: 01a2abd1-d31b-7b63-a8e3-fded2d5dc1ab
type: usecase
title: Sample the sensors
level: system-step
actor: none
secondary_actors: [Timer, SensorHardware, Clock, NonVolatileStore]
contexts: [weather]
concepts: [Sensor, Calibration, Reading, MeasurementKind, DailyExtremes, Extreme, Timer, SensorHardware, Clock, NonVolatileStore]
extends: UC-007
needs: []
requirement: [REQ-001, REQ-002, REQ-007, REQ-008]
realises: [FR-001, FR-006, FR-012, FR-013, NFR-002, NFR-005]
status: approved
---

# UC-001: Sample the sensors

## Goal

Every Sensor has a fresh, corrected Reading, or is marked missing, and the 24-hour extremes include it, without anyone
acting.

**Trigger:** a tick of the Timer on which a Sensor is due: each Sensor once a second (NFR-005), spread over the 60
ticks so no tick carries them all.

## Preconditions

- The station has started (UC-007): each Sensor's Calibration and DailyExtremes are loaded.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) ·
[robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `onTick()` | 1 | the station has started | for each Sensor due: a Reading is kept, corrected by its Calibration, or missing; the Sensor is `Working` or `Failed`; a primary's Reading is in DailyExtremes and Readings older than 24 hours are gone; once a minute DailyExtremes is saved whole | AC-001-01 to AC-001-11 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the tick and run the jobs due | Schedule | application | mechanism: tick schedule | one beat for all work, so nothing runs half-done beside it |
| run one sampling job | SamplingService | application | controller | it is the use case |
| know the time of this tick | `weather.ClockPort` | port | mechanism: the time | read once per tick, passed down |
| read the device | `weather.SensorPort` | port | mechanism: device reading | each device behind its own adapter (NFR-006) |
| correct the raw value and check its range; set the Sensor's state | Sensor | domain | mechanism: correction and range | it holds the Calibration and the range (RULE-001, RULE-002) |
| leave a missing Reading out of the extremes | DailyExtremes | domain | mechanism: missing values | RULE-002, RULE-003 |
| add a Reading, roll the window, keep each Extreme with its time | DailyExtremes | domain | information expert | it holds the window (RULE-003) |
| save DailyExtremes whole once a minute | `weather.StorePort` | port | mechanism: keeping | a power cut mid-save leaves the last whole copy |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: one job runs at a time on the tick |
| What else runs at the same time? | UC-002 reads the Readings on the same tick, after this job, so it never sees a half-sampled set. UC-004 commits a Calibration between jobs, so a Reading is corrected wholly by the old or wholly by the new one (AC-004-06). UC-005 changes the time between jobs; the window is re-cut there (AC-005-04). UC-003 reads an Extreme between jobs. |
| How consistent is it? | each aggregate is changed whole inside one job; DailyExtremes is saved whole once a minute |
| What if a part crashes mid-way? | a power cut loses at most the last minute of extremes; a cut during the save leaves the previous copy (AC-001-10) |
| What does the actor see while waiting? | no actor; the display (UC-002) shows each value within 2 s (NFR-001) |
| What does it cost? | five device reads a second and one save a minute; the window holds 4 × 1,440 minute entries |
| Pattern and decision | cyclic executive (the tick schedule mechanism); no ADR yet: the adapters' technology is in Choices still open |

## Main success scenario

1. The Timer ticks; the system takes the time from the Clock.
2. For each Sensor due on this tick, the system reads its SensorHardware.
3. The system corrects the raw value by the Sensor's Calibration, finds it inside the Sensor's range, keeps the
   Reading with the time, and marks the Sensor `Working`.
4. For a primary, the system adds the Reading to DailyExtremes, drops Readings older than 24 hours, and keeps the
   highest and lowest of each primary as its Extremes, each with its time.
5. Once a minute, the system saves DailyExtremes whole to the NonVolatileStore.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-001-state.puml) · [Sensor lifecycle](../../ontology/weather/diagrams/sensor-states.puml)

```mermaid
flowchart TD
  S1["1. Tick; take the time"] --> S2["2. Read each due Sensor"]
  S2 --> S3["3. Correct, check range, keep Reading"]
  S3 --> S4["4. Add to DailyExtremes, roll window"]
  S4 --> S5["5. Save once a minute"]
  S3 -- "3a. no answer or out of range" --> E3a["Reading missing; Sensor Failed"]
  S3 -- "3b. Failed Sensor answers again" --> E3b["Sensor Working; shown again"]
  S4 -- "4a. wind" --> E4a["Extreme keeps the direction too"]
  S4 -- "4b. equal to the high" --> E4b["later one kept"]
  S4 -- "4c. the high falls out" --> E4c["next highest becomes the high"]
  S5 -- "5a. power cut mid-save" --> E5a["last whole copy stays"]
```

## Extensions

- **3a.** The SensorHardware gives no answer, or a value outside the Sensor's range: the Reading is missing, the
  Sensor becomes `Failed`, and the missing Reading is not added to DailyExtremes (RULE-002).
- **3b.** A `Failed` Sensor answers in range again: the Sensor becomes `Working` and its Reading is kept as in step 3.
- **4a.** The Reading is wind speed: the Extreme also keeps the wind direction Reading of the same tick (OPEN-001).
- **4b.** The Reading equals the current high or low: the later one is kept, with its time (RULE-003).
- **4c.** The current high or low is now older than 24 hours: it drops out, and the highest or lowest left becomes the
  Extreme.
- **5a.** The power goes during the save: the previous whole copy stays in the NonVolatileStore.

### At any step

- **\*a.** The jobs due on one tick would take longer than the tick: they are spread so that no tick's work is missed
  (NFR-002).

## Postconditions

- On success: each Sensor due has a Reading with this tick's time, or is `Failed` with a missing Reading; DailyExtremes
  covers exactly the last 24 hours.
- On any failure: what was saved before stays saved; no wrong value is ever kept as a Reading.

## Business rules

- RULE-001, RULE-002, RULE-003.

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Open questions

- OPEN-001: which value a wind high or low is taken on
- OPEN-009: the tick budget on the target machine
- OPEN-010: wind speed from the cup counter

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How often is DailyExtremes saved? | once a minute | assumed, not asked: once a minute; a power cut loses at most a minute |
| 2026-12-25 | Is a missing Reading counted in the extremes? | no | assumed, not asked: no (RULE-002) |
| 2026-12-25 | What else runs at the same time? | everything on one tick, one job at a time | assumed, not asked: the tick schedule mechanism |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-001 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-001? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
