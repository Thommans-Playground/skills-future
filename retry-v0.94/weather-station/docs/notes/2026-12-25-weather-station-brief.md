---
uid: 01a2abc6-844d-7c90-9a2f-c3fef9636eb6
type: note
date: 2026-12-25
with: [brief author (unknown)]
about: The brief for a weather monitoring station, filed as a reference, with its asks pulled out
---

# Weather station brief

**Source:** [the brief](../references/2026-12-25-weather-station-brief.md), a paraphrase of the requirements in
Booch et al., *Object-Oriented Analysis and Design with Applications*, 3rd ed., chapter 11. Author and date of the
paraphrase: unknown; filed 2026-12-25.

**Summary:** a small station that measures wind, temperature, barometric pressure and humidity on its own, derives
wind chill, dew point and two trends, keeps the 24-hour high and low of the primary measurements, shows everything on
an LCD at all times, and answers keypad requests for a high or low with the time it happened. The user can calibrate
the sensors and set the clock. Sensors and devices must be replaceable without disturbing the rest. Hardware: a PC or
handheld, a clock, remote sensors, a wind boom (16-point vane, cups that pulse a counter), a keypad, an LCD and a
1/60 s timer.

## As restated

The asks pulled out, each filed as a request in [weather monitoring](../requirements/weather-monitoring.md):

- The station measures wind speed and direction, temperature, barometric pressure and humidity, without anyone
  acting (REQ-001).
- It derives wind chill, dew point, the temperature trend and the pressure trend from those measurements (REQ-001).
- It keeps the current time and date, and the highest and lowest value of each primary measurement over the previous
  24 hours (REQ-002).
- A display shows all eight measurements and the time and date at all times (REQ-002).
- On the keypad, the user asks for the 24-hour high or low of one primary measurement, and sees it with the time it
  happened (REQ-003).
- The user calibrates the sensors against known values, and sets the time and date (REQ-004).
- A sensor or device can be added or replaced without changing the rest of the software (REQ-005).

## To check

- **Numbers, possible.** "the four primary measurements" against five measured quantities ("wind speed and
  direction, temperature, barometric pressure and humidity"), and "all eight measurements". It adds up if wind
  speed and direction count as one measurement: 4 primaries + 4 derived = 8. Assumed so; OPEN-001 asks which value a
  wind high or low is taken on.
- **Vague.** "the previous 24 hours": a rolling window or since midnight? OPEN-002.
- **Vague.** "the temperature trend": over what period, and shown how (rising, falling, steady)? OPEN-003.
- **Loose end.** Nothing says what the station shows when a sensor fails or the power goes. OPEN-004.
- **Vague.** "a PC or handheld": which, or both? OPEN-005.
- **Assumed.** The units (metric or imperial) are never named. OPEN-006.
- **Loose end.** Who uses it and where it stands (home, farm, marina, school) is not said. OPEN-007.

## Asked

No one could be asked; each question was settled with the recommended answer and is marked as assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | What is the brief? | reference document | assumed: reference document |
| 2026-12-25 | Name it | 2026-12-25-weather-station-brief | assumed: 2026-12-25-weather-station-brief |
| 2026-12-25 | File it in | docs/references/ | assumed: docs/references/ |
| 2026-12-25 | Then what? | pull out the asks; note questions | assumed: pull out the asks and note questions |
| 2026-12-25 | Are the brief's statements asks? | yes | assumed: yes |
| 2026-12-25 | Depth | L: no requirements yet, a new product | assumed: L |
| 2026-12-25 | New capability "weather monitoring" for the asks? | yes | assumed: yes |
| 2026-12-25 | File the open items found by the check? | yes | assumed: yes |

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Measure and derive | ask | [REQ-001](../requirements/weather-monitoring.md) | UC-001, UC-002 | approval of the drafts, then ADRs for the adapters, then /vbench:tdd | capture, discover, plan, requirements, ontology, architecture, usecase, build-plan 2026-12-25: UC-001, UC-002 drafted; plans proposed |
| History, time and display | ask | [REQ-002](../requirements/weather-monitoring.md) | UC-001, UC-002, UC-005 | approval of the drafts, then ADRs for the adapters, then /vbench:tdd | capture, discover, plan, requirements, ontology, architecture, usecase, build-plan 2026-12-25: UC-001, UC-002, UC-005 drafted; plans proposed |
| Keypad high and low | ask | [REQ-003](../requirements/weather-monitoring.md) | UC-003 | approval of the drafts, then ADRs for the adapters, then /vbench:tdd | capture, discover, plan, requirements, ontology, architecture, usecase, build-plan 2026-12-25: UC-003 drafted; plan proposed |
| Calibrate and set the clock | ask | [REQ-004](../requirements/weather-monitoring.md) | UC-004, UC-005 | approval of the drafts, then ADRs for the adapters, then /vbench:tdd | capture, discover, plan, requirements, ontology, architecture, usecase, build-plan 2026-12-25: UC-004, UC-005 drafted; plans proposed |
| Replaceable sensors and devices | ask | [REQ-005](../requirements/weather-monitoring.md) | weather hexagon, one adapter per device | approval of the drafts, then ADRs for the adapters, then /vbench:tdd | capture, discover, plan, requirements, ontology, architecture, usecase, build-plan 2026-12-25: NFR-006 met by design; no use case of its own |
| Seven questions from the check | open item | [OPEN-001 to OPEN-007](../project/open.md) | REQ-001 to REQ-005 | decide | capture 2026-12-25 |
