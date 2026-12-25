---
uid: 01a2abce-f25c-7fd6-830e-c738061f132c
type: architecture
updated: 2026-12-25
status: draft
system: weather station
release: none yet
---

# Weather station: solution architecture

One small program on a PC or handheld (CTX-002) that reads six sensor devices, keeps the weather and the rainfall, and draws it on an LCD.
Context: [system context](../requirements/context.md). The structure is one hexagon: [hexagons](hexagons.md).
What is kept: [data](data/weather.md).

## Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| weather hexagon: core and application | yes, draft | no | designed only | Plan stage |
| device adapters | ports only | no | designed only | their technology waits for OPEN-005 and the hardware (Choices still open in [hexagons](hexagons.md)) |

## Decisions at a glance

None recorded yet. The open choices (language and runtime, store medium, each device's interface) are listed in
[hexagons](hexagons.md#choices-still-open), each waiting for `/vbench:adr`.

## Logical view

One process, no network, one trust zone: everything runs on the station. The core and its application layer are the
[weather hexagon](hexagons.md#weather); devices are reached only through its ports.

## Process view

One thread of work. The 1/60 s timer interrupt only raises a flag; the main loop runs the jobs due on that tick, one at
a time, each short enough to finish before the next tick (NFR-002). This is the "tick schedule" mechanism in
[hexagons](hexagons.md#shared-mechanisms): it is why no job, such as a calibration, ever sees a sampling job half-done.

## How each quality is met

| Requirement | Part that meets it |
|---|---|
| NFR-001 values under 2 s old | tick schedule: each sensor read once a second, the report redrawn once a second |
| NFR-002 each tick's work inside the tick | tick schedule: jobs spread over ticks; display redraws only changed fields |
| NFR-003 derived values within 0.5 °C | `WeatherCalculator`, RULE-004 and RULE-005 |
| NFR-004 lookup within 3 key presses | keypad modes: `HIGH` or `LOW`, then the measurement key |
| NFR-005 each input read once a second | tick schedule |
| NFR-008 no rain gauge tip lost | the rain gauge adapter counts tips between reads (how is a choice still open in [hexagons](hexagons.md#choices-still-open)); the tick schedule reads the count once a second |
| NFR-006 a device swap touches only its adapter | one adapter per device behind `SensorPort`, `DisplayPort`, `KeyInput` |
| NFR-007 same core on PC and handheld | the core imports no device code; only adapters differ |
