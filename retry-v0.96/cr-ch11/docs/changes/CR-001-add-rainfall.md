---
id: CR-001
uid: 01a2add0-eefc-732c-bb88-061c8b9f02ad
type: change-request
title: Add a rain gauge, and show, look up and calibrate rainfall
status: done
changes: [FR-007, AC-001-01, AC-002-01, AC-002-07, AC-003-01, AC-003-05, AC-006-01, AC-007-04, UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, MeasurementKind, Sensor, SensorHardware, Calibration, Extreme, WeatherReport, Units, KeypadMode, Display, NonVolatileStore, RULE-001, RULE-008, REQ-011, FR-016, FR-017, FR-018, FR-019, FR-020, FR-021, NFR-008, CTX-014, RainfallTotal, RULE-009, RULE-010, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16, AC-001-17, AC-001-18, AC-001-19, AC-002-10, AC-003-09, AC-003-10, AC-003-11, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-005-05, AC-007-06, AC-007-07, AC-008-05]
work_item:
usecases: [UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008]
size: XXL
computed_size: XXL
depth: L
decision:
requested_by: customer
date: 2026-12-25
---

# CR-001: Add a rain gauge, and show, look up and calibrate rainfall

## What changes

Agreed records that change:

- **FR-007** says "show all eight measurements and the time and date". It is dropped: with rainfall there are nine.
  **FR-018** replaces it and names the rainfall.
- **AC-001-01** counts the reads of five Sensors; it will count the rain gauge too.
- **AC-002-01** lists eight values on the display and proves FR-007; it will list nine and prove FR-018.
- **AC-002-07** lists which values a failed Sensor blanks; it gains the rain gauge, which blanks only the rainfall.
- **AC-003-01** and **AC-003-05** say "the eight values are still shown" and list eight lookups; they will say nine
  values and add the rainfall high.
- **AC-006-01** checks temperature, pressure and wind speed in each Units; it adds rainfall, millimetres or inches.
- **AC-007-04** says an unreadable store starts with no Calibration, empty DailyExtremes and metric Units; it adds an
  empty RainfallTotal.
- **UC-001 to UC-008** each gain the rain gauge in their steps, extensions and criteria, and go back to draft.
- **MeasurementKind** gains rainfall, a measured kind that is not a primary: ten kinds, nine shown.
- **Sensor** and **SensorHardware**: six Sensors; the rain gauge counts the tips of its bucket.
- **Calibration** and **RULE-001**: a Calibration was one offset; the rain gauge's is a factor on the nominal amount
  of each tip, because a tipping bucket's error grows with the rain.
- **RULE-008**: a rain gauge Calibration is accepted only when tips were counted and the factor is within limits.
- **Extreme**: also the highest rain rate, high only, with its time.
- **WeatherReport**: nine values, the ninth being the rainfall over the previous 24 hours.
- **Units**: metric shows millimetres, imperial inches.
- **KeypadMode**: a `RAIN` key; while the rain gauge is being calibrated the time-out counts from the last tip or key.
- **Display** and **NonVolatileStore**: their sources follow FR-018 and FR-021.

Records the change adds: REQ-011; FR-016 to FR-021; NFR-008; CTX-014; the concept RainfallTotal; RULE-009 and
RULE-010; criteria AC-001-12 to AC-001-19, AC-002-10, AC-003-09 to AC-003-11, AC-004-08 to AC-004-11, AC-005-05,
AC-007-06, AC-007-07 and AC-008-05.

## Why

The customer asked for it in a message filed as
[the rainfall change request note](../notes/2026-12-25-rainfall-change-request.md) (IN-UNK-007): users want to
know how much rain has fallen, shown at all times in inches or millimetres, with its 24-hour high and when it
happened, and the gauge calibrated against a known amount of water.

## Impact

`trace.py FR-001 FR-006 FR-007 FR-008 FR-009 FR-011 FR-012 FR-013 FR-014 FR-015 NFR-005 CTX-008` reaches every use
case, 53 criteria, RULE-001, RULE-002, RULE-003, RULE-007 and RULE-008. `change_size.py` names five use cases, eleven
concepts, two rules, the architecture overview and five approved plans. Read against the records, and by the
ontology's words where no ID is written:

**Requirements.** FR-007 is wrong ("eight"): dropped, FR-018 replaces it. FR-001, FR-006, FR-008 and NFR-005 still
hold word for word, because rainfall is kept out of the four primaries (CTX-008 stays true): rainfall gets its own
rows instead, FR-016 (measure), FR-017 (24-hour total), FR-019 (highest rain rate), FR-020 (keypad lookup), FR-021
(through a power loss) and NFR-008 (no tip lost). The calibration ask is covered by FR-009 ("a known reference
value"), and the units ask by FR-011 ("every value shown"), assumed to follow the metric or imperial choice
(OPEN-016). FR-012, FR-013, FR-014 and FR-015 hold, with the rain gauge as one more Sensor; FR-012 and FR-014 can
only see a gauge whose counter does not answer, never a blocked funnel (OPEN-018). NFR-001, NFR-002, NFR-003 and
NFR-004 hold; NFR-002 carries one more read a second (OPEN-009). NFR-006 holds for swapping the gauge later, but this
change, a new kind of measurement, touches the core as well as an adapter (OPEN-020). CTX-014 is the gauge;
context.md's purpose, boundary and diagram gain it.

**Ontology.** Besides the concepts and rules above: the new aggregate RainfallTotal (the rolling 24-hour rain, kept
apart from DailyExtremes, which keeps highs and lows of primaries only); RULE-009, how the total and the rain rate
roll; RULE-010, water poured to calibrate is not rain. RULE-002, RULE-003 and RULE-007 hold unchanged. The weather
context canvas and the ontology index list the new concept and rules. The Sensor lifecycle keeps its states.

**Architecture.** The overview (five devices become six), the hexagons page (a rain gauge adapter behind
`SensorPort`, whose contract stays "a raw value in SI units"; RainfallTotal in the core; the tick schedule, keeping
and showing mechanisms; a new choice still open: how tips are counted so none is lost) and the weather data page (a
factor column in `ws_sensor`, a new record `ws_rainfall`).

**Use cases.** UC-001 samples the gauge and keeps RainfallTotal; UC-002 shows rainfall; UC-003 looks up the rainfall
high; UC-004 calibrates the gauge with poured water; UC-005 re-cuts the rain window when the clock is set; UC-006
converts rainfall; UC-007 loads and checks it at start-up; UC-008 clears its Calibration. Their sequence diagrams and
the class diagrams that show a WeatherReport or the aggregates are redrawn. No `needs:` changes, so the build order
(`order.py`) stays as it is. No new use case: each ask is a new path through a goal that exists.

**Plans.** All eight plans were approved: each gets its changed steps and a `CR-001` entry in its log, and goes back
to proposed.

**Decisions, code and tests.** No ADR exists and no code or test exists yet: nothing to change.

**Not checked.** No reviewer agent was run to try to disprove this at depth L: none could be started in this run.
Domain facts (tipping-bucket behaviour, snow) are from general knowledge, not looked up.

## Size

- XXL, as `change_size.py` said: agreed concepts and rules change (Calibration, Extreme, KeypadMode,
  MeasurementKind, RULE-001, RULE-008, Sensor, SensorHardware, Units, WeatherReport); five use cases by written ID,
  eight on reading; the ontology; the architecture overview; five approved plans by written ID, eight on reading.
- Depth L: the whole set is drafted. Criticality is C2, so no step up.

## Decision

Decided: assumed: yes · by: no one could be asked; the trial's standing instruction · date: 2026-12-25 · reason: the size and the scope as assessed

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Size XXL, as assessed: go ahead with the change? | yes | assumed: yes |

## Timeline

| Date | Step | What | Where |
|---|---|---|---|
| 2026-12-25 | requested | add a rain gauge; show, look up and calibrate rainfall | IN-UNK-007 |
| 2026-12-25 | assessed | size XXL, 28 agreed records touched, 32 added | `change_size.py` |
| 2026-12-25 | approved | assumed: yes to size XXL and the scope (no one could be asked) | this file, Asked |
| 2026-12-25 | changed | requirements: FR-007 dropped for FR-018; REQ-011, FR-016, FR-017, FR-019, FR-020, FR-021, NFR-008 added as Draft; CTX-014 added, context back to draft | b08c6ad |
| 2026-12-25 | changed | ontology, back to draft: MeasurementKind, Sensor, SensorHardware, Calibration, Extreme, WeatherReport, Units, KeypadMode, Display, NonVolatileStore, RULE-001, RULE-008; added RainfallTotal, RULE-009, RULE-010; weather canvas and index | b08c6ad |
| 2026-12-25 | changed | architecture, back to draft: overview, hexagons, weather data and its diagram | b08c6ad |
| 2026-12-25 | changed | use cases, back to draft: UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, with their diagrams and the overview | 7a794d4 |
| 2026-12-25 | changed | criteria changed: AC-001-01, AC-002-01, AC-002-07, AC-003-01, AC-003-05, AC-006-01, AC-007-04 | 7a794d4 |
| 2026-12-25 | changed | criteria added: AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16, AC-001-17, AC-001-18, AC-001-19, AC-002-10, AC-003-09, AC-003-10, AC-003-11, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-005-05, AC-007-06, AC-007-07, AC-008-05 | 7a794d4 |
| 2026-12-25 | changed | plans of UC-001 to UC-008: steps changed, a CR-001 log entry each, back to proposed | 7a794d4 |
| 2026-12-25 | done | every record in changes: changed; check.py Broken 0; nothing approved: every changed record waits for the customer | `check.py` |
