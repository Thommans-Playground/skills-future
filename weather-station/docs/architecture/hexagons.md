---
uid: 01a2ab55-c6a6-7847-993c-ea08a709ef8a
type: architecture
---

# Hexagons: one per bounded context

One program on a PC or handheld (NFR-004). `weather` is the core; every device sits behind its own adapter, so the
core speaks only of sensors, readings and reports (NFR-001).

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| devices | weather | anti-corruption layer | `weather.SensorDevices`, `weather.Clock`, weather | one adapter per device | raw counts and voltages never reach the core |
| weather | devices | published language | `weather.Display`, weather | LCD adapter | the core hands over a weather report, not pixels |
| keypad | weather | anti-corruption layer | the driving ports below | keypad adapter | key codes become commands |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| sampling | sensors are read and the display redrawn on a steady beat | the 1/60 s timer drives `weather.Tick`; the core counts ticks to each sensor's interval and the redraw interval (OPEN-002) | port `weather.Tick`; adapter timer | weather | UC-001 |
| device wrapping | every device is reached through one small interface, so one can be added or swapped alone (NFR-001) | a port per device role; one adapter per physical device, chosen at start-up | ports `weather.SensorDevices`, `weather.Clock`, `weather.Display`; adapters per device | weather | all |
| calibration | every raw value is corrected the same way (RULE-003) | `Sensor.read(raw)` applies its Calibration before anything else sees the value | core policy | weather | UC-001, UC-003, UC-006 |
| missing values | no good reading shows as missing, and so does what depends on it (RULE-004) | a Reading with no value; DerivedMeasures returns missing when an input is missing | core policy | weather | UC-001, UC-002 |
| units | values are kept in standard units and converted only to show them (FR-012) | `StationSettings.show(reading)` converts for the WeatherReport | core policy | weather | UC-001, UC-002, UC-005 |
| the time | every reading and extreme carries the clock's time | `weather.Clock`, fixed in tests | port `weather.Clock`; adapter clock | weather | UC-001, UC-002, UC-004 |
| keeping | calibrations, settings and the day's readings survive a power loss (FR-014) | saved after each change through `weather.Store`; loaded at start-up | port `weather.Store`; adapter flash file | weather | UC-001, UC-003, UC-005, UC-006 |

## weather

**Kind:** core · **Built as:** one program

### Why this hexagon

Measuring, deriving, keeping and showing change together and use the same words. A small device: one hexagon.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Sensor | its calibration | RULE-002, RULE-003, RULE-006 | [Sensor](../ontology/weather/sensor.md#lifecycle) |
| DailyExtremes | its readings for the day | RULE-001 | |
| StationSettings | | | |

Domain services: DerivedMeasures (wind chill, dew point, trends; RULE-004, RULE-005).

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `weather.Tick` | driving | call | one timer beat | timer | the timer in the device, a test in tests |
| `weather.ShowExtreme` | driving | call | show a 24-hour high or low | keypad | the keypad and tests |
| `weather.Calibrate` | driving | call | calibrate a sensor, or clear it | keypad | the keypad and tests |
| `weather.SetClock` | driving | call | set the time and date | keypad | the keypad and tests |
| `weather.ChooseUnits` | driving | call | choose the units shown | keypad | the keypad and tests |
| `weather.Start` | driving | call | check the devices and load what was kept | start-up | the program's start and tests |
| `weather.SensorDevices` | driven | call | a raw value from each device | core | a fake per device in tests; a new device adds an adapter |
| `weather.Clock` | driven | call | the time now; set it | core | a fixed clock in tests |
| `weather.Display` | driven | call | draw a weather report, a message or an extreme | core | a fake that records what it was given |
| `weather.Store` | driven | call | keep and load calibrations, settings and readings | core | a fake in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| timer | `Tick` | the 1/60 s interrupt | |
| keypad | the five keypad ports | not chosen | key codes to commands |
| temperature, pressure, humidity | `SensorDevices` | remote sensors | one adapter each |
| wind vane, cup counter | `SensorDevices` | the wind boom | the vane gives one of 16 positions; the counter gives turns |
| clock | `Clock` | the hardware clock | |
| LCD | `Display` | off-the-shelf graphic LCD | layout is the adapter's |
| flash file | `Store` | not chosen | |

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| keypad, flash file | weather | the platform: PC or handheld, and its language | the product owner (NFR-004) | /vbench:adr, not started |
