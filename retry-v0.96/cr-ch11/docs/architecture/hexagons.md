---
uid: 01a2abd7-e0c2-77d7-bad7-c3d9f4bf280f
type: architecture
updated: 2026-12-25
status: draft
---

# Hexagons: one per bounded context

The station has one bounded context, [weather](../ontology/weather/README.md), so one hexagon. Every device sits
outside it behind its own adapter: that is how a new sensor or display touches only its adapter (NFR-006), and how
every test runs with fakes instead of hardware.

```mermaid
flowchart LR
  TI["Timer"] --> TA["tick adapter"]
  KP["Keypad"] --> KA["keypad adapter"]
  PW["Power-on"] --> SA["start-up adapter"]
  subgraph H["weather hexagon"]
    direction TB
    APP["application: sampling, report, keypad controller, start-up"]
    CORE["core: Sensor, DailyExtremes, RainfallTotal, StationSettings, WeatherCalculator, KeypadMode"]
    APP --> CORE
  end
  TA --> APP
  KA --> APP
  SA --> APP
  APP --> SP["SensorPort: 6 device adapters"]
  APP --> CP["ClockPort: clock adapter"]
  APP --> DP["DisplayPort: LCD adapter"]
  APP --> ST["StorePort: store adapter"]
```

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| SensorHardware | weather | anti-corruption layer | `weather.SensorPort`, weather | one per device: temperature, pressure, humidity, wind vane, wind cups, rain gauge | raw counts, pulses, vane codes and bucket tips become SI values at the edge; a new device is a new adapter |
| Clock | weather | anti-corruption layer | `weather.ClockPort`, weather | clock adapter | the device's time format stays out |
| Timer | weather | anti-corruption layer | `weather.Tick`, weather | tick adapter (the interrupt handler) | the interrupt only calls the core; no work in the handler |
| Keypad | weather | anti-corruption layer | `weather.KeyInput`, weather | keypad adapter | scan codes become key names (OPEN-012) |
| Display | weather | anti-corruption layer | `weather.DisplayPort`, weather | LCD adapter | the core says what to show, not how to draw it |
| NonVolatileStore | weather | anti-corruption layer | `weather.StorePort`, weather | store adapter | the medium stays out; saves are whole |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| tick schedule | All work happens one job at a time, on the Timer's beat, so no job ever sees another half-done | A cyclic executive: the tick adapter calls `Tick.onTick()`; the core's `Schedule` runs the jobs due on this tick (keypad every tick, each sensor once a second, the rain gauge's tip count included, report once a second, saves once a minute), each short enough to finish inside the tick (NFR-002); nothing runs in the interrupt itself | core policy `Schedule`, port `weather.Tick` | weather | UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008 |
| the time | Every Reading, Extreme and the report take the time from one place | `ClockPort.now()` read once per tick and passed down; `ClockPort.set()` only when the maintainer sets the clock (UC-005) | port `weather.ClockPort`, clock adapter | weather | UC-001, UC-002, UC-003, UC-005, UC-007 |
| device reading | Each device is read the same way, whatever it is | `SensorPort.read()` returns a raw value in SI units or `NoAnswer`; for the rain gauge, the nominal rain of the tips counted since the last read (0.254 mm a tip, CTX-014); one adapter per device; the adapter list is the only place devices are named (NFR-006) | port `weather.SensorPort`, six adapters | weather | UC-001, UC-007 |
| correction and range | A raw value is corrected by its Calibration and checked against its range before anyone sees it (RULE-001, RULE-002) | `Sensor.correct(raw, now)` returns a Reading (the raw value plus the offset, or for the rain gauge times the factor), missing when out of range, and moves the Sensor to `Working` or `Failed` | core policy on `Sensor` | weather | UC-001, UC-004, UC-007 |
| missing values | A missing value stays missing through every sum and is never counted (RULE-002, RULE-003) | `Reading.missing`; `WeatherCalculator` returns missing for a missing input; `DailyExtremes.add()` and `RainfallTotal.add()` skip missing | core policy | weather | UC-001, UC-002, UC-003 |
| units at the edge | Values are kept in SI units and converted only when shown (RULE-007) | `Units.format(kind, value)` called by the report and the lookup only | core policy on `Units` | weather | UC-002, UC-003, UC-006 |
| keeping | DailyExtremes, RainfallTotal, each Sensor's Calibration and StationSettings survive a power cut, each saved whole (FR-013, FR-021) | `StorePort.save(record)` writes a new copy then swaps it in, so a cut mid-save leaves the old copy; DailyExtremes and RainfallTotal once a minute, a Calibration or StationSettings at once on commit | port `weather.StorePort`, store adapter (Choices still open) | weather | UC-001, UC-004, UC-006, UC-007, UC-008 |
| keypad modes | A key means one thing at a time, set by the one KeypadMode | `KeypadController.keyPressed(key)` dispatches on `KeypadMode`; a key with no meaning in the mode is ignored; 30 s with no key returns to `Normal` uncommitted (calibrating the rain gauge: 30 s with no key and no tip) | core policy `KeypadMode`, application `KeypadController` | weather | UC-003, UC-004, UC-005, UC-006, UC-008 |
| showing | The nine values and the time are always on screen; a lookup or a prompt uses its own line and never hides them (FR-018) | `DisplayPort.show(WeatherReport)` once a second, redrawing only fields that changed; `DisplayPort.message(text)` for the message line | port `weather.DisplayPort`, LCD adapter | weather | UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008 |
| refusals | A refused entry changes nothing and says why, word for word | the core returns `Refused(message)`; the controller shows it on the message line and stays in its mode | core policy | weather | UC-004, UC-005 |

## weather

**Kind:** core · **Built as:** one module, `weather`, in the station's single program

### Why this hexagon

Everything in the weather context changes together when a weather rule changes, and nothing in it changes when a
device does ([why this boundary](../ontology/weather/README.md)). SOSA/SSN and Observations and Measurements draw the
same line between the observation model and the devices that host it. It is a module, not a service: one small
program on one machine with no network, where a process boundary would add cost and no benefit.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Sensor | its Calibration | RULE-001, RULE-002, RULE-008 | [Sensor](../ontology/weather/sensor.md#lifecycle) |
| DailyExtremes | its window of Readings and its Extremes | RULE-003 | none |
| RainfallTotal | its window of rain by the minute, its total and its rate high | RULE-009, RULE-010 | none |
| StationSettings | its Units | RULE-007 | none |

Domain services: `WeatherCalculator` (wind chill, dew point, trends: RULE-004, RULE-005, RULE-006). Controller state:
`KeypadMode` ([lifecycle](../ontology/weather/keypad-mode.md#lifecycle)). Events it publishes: none; signals in are
`tick`, `key_pressed` and `power_on`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `weather.Tick` | driving | call | run the jobs due on this tick | tick adapter | a test drives time tick by tick |
| `weather.KeyInput` | driving | call | one key press | keypad adapter | a test presses keys; PC and handheld keypads differ |
| `weather.PowerOn` | driving | call | start the station | start-up adapter | a test starts from any saved state |
| `weather.SensorPort` | driven | call | a raw value in SI units, or no answer | sampling, start-up | six devices now, others later (NFR-006, OPEN-020); fakes in tests |
| `weather.ClockPort` | driven | call | now; set the time | every use case | a fake clock makes the 24-hour window testable |
| `weather.DisplayPort` | driven | call | show the report; show a message | report, keypad controller | PC screen and LCD differ (NFR-007); a fake records what was shown |
| `weather.StorePort` | driven | call | load and save a record whole | sampling, keypad controller, start-up | the medium differs by platform; a fake can cut the power mid-save |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| tick adapter | `weather.Tick` | not chosen | the interrupt handler sets a flag; the main loop calls `onTick()` |
| keypad adapter | `weather.KeyInput` | not chosen | OPEN-012 |
| start-up adapter | `weather.PowerOn` | not chosen | the program's entry point |
| temperature, pressure, humidity adapters | `weather.SensorPort` | not chosen | one each |
| wind vane adapter | `weather.SensorPort` | not chosen | 16 positions to degrees (CTX-004) |
| wind cups adapter | `weather.SensorPort` | not chosen | pulses per second to speed; OPEN-010 |
| rain gauge adapter | `weather.SensorPort` | not chosen | counts bucket tips between reads, none lost (NFR-008); returns tips × 0.254 mm (CTX-014) |
| clock adapter | `weather.ClockPort` | not chosen | |
| LCD adapter | `weather.DisplayPort` | not chosen | |
| store adapter | `weather.StorePort` | not chosen | write-new-then-swap |

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| all adapters | weather | the language and runtime of the station program | OPEN-005: PC, handheld or both | /vbench:adr, not started |
| store adapter | weather | where and how records are kept through a power cut | OPEN-005 | /vbench:adr, not started |
| sensor adapters | weather | how each sensor is wired and read (serial, analogue input, counter) | the hardware's data sheets | /vbench:adr, not started |
| rain gauge adapter | weather | how tips are counted so none is lost between reads: a hardware counter or an edge interrupt that only counts, with the contact debounced (NFR-008) | the gauge's data sheet | /vbench:adr, not started |
| LCD adapter | weather | the display's driver and layout | the LCD model | /vbench:adr, not started |
| keypad adapter | weather | the keys and their codes | OPEN-012 | /vbench:adr, not started |
| tick adapter, clock adapter | weather | how the timer interrupt and the clock are reached | OPEN-005 | /vbench:adr, not started |
