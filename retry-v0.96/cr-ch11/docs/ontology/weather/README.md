---
context: weather
kind: core
status: draft
---

# Weather

Turns raw device values into trustworthy weather: corrects and checks each reading, keeps the rolling 24-hour
extremes and rainfall, works out the derived values, and decides what the display shows and what each key means.

**Not responsible for:** talking to any particular device. Each device (SensorHardware, Clock, Timer, Keypad,
Display, NonVolatileStore) is outside, reached through its own adapter, so a new device changes nothing here (NFR-006).

## Why this boundary

Everything here changes together when the weather rules change, and nothing here changes when a device does. It is one
small product with one team and one deployment: splitting readings from settings would add a seam with nothing to
gain. W3C SOSA/SSN and OGC Observations and Measurements draw the same line between the observation model (Sensor,
Observation, ObservableProperty) and the platforms and devices that host it; WMO WIGOS keeps instrument and
calibration metadata with the station's observations. All three are listed, unverified, in
[domain references](../../references/domains.md).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| Sensor | aggregate-root | Unchecked → Working ↔ Failed; back to Unchecked when its calibration is cleared |
| Calibration | value-object | |
| Reading | value-object | |
| MeasurementKind | value-object | |
| DailyExtremes | aggregate-root | |
| RainfallTotal | aggregate-root | |
| Extreme | value-object | |
| Trend | value-object | |
| WeatherReport | value-object | |
| WeatherCalculator | domain-service | |
| StationSettings | aggregate-root | |
| Units | value-object | |
| KeypadMode | value-object | Normal ↔ ShowingExtreme, Calibrating, SettingClock, ChoosingUnits |

## What others may use

Nothing: the station is one context. Devices only send signals in (a tick, a key press, a power-on) and receive
calls out.

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| SensorHardware | a sensor port, one adapter per kind of device | anti-corruption layer | raw counts, pulses, vane positions and bucket tips become Readings at the edge |
| Clock | a clock port | anti-corruption layer | the device's time format stays out of the core |
| Timer | the tick, a driving adapter | anti-corruption layer | the interrupt becomes a call to the core |
| Keypad | the key press, a driving adapter | anti-corruption layer | scan codes become key names |
| Display | a display port | anti-corruption layer | the core says what to show, not how to draw it |
| NonVolatileStore | a store port | anti-corruption layer | the storage medium stays out of the core |

## Model

```mermaid
classDiagram
  direction LR
  class Sensor { <<aggregate-root>> }
  class Calibration { <<value-object>> }
  class Reading { <<value-object>> }
  class MeasurementKind { <<value-object>> }
  class DailyExtremes { <<aggregate-root>> }
  class RainfallTotal { <<aggregate-root>> }
  class Extreme { <<value-object>> }
  class WeatherCalculator { <<domain-service>> }
  class Trend { <<value-object>> }
  class WeatherReport { <<value-object>> }
  class StationSettings { <<aggregate-root>> }
  class Units { <<value-object>> }
  class KeypadMode { <<value-object>> }
  Sensor "1" *-- "0..1" Calibration : has
  Sensor "1" --> "1" MeasurementKind : measures
  Sensor "1" --> "0..*" Reading : produces
  DailyExtremes "1" *-- "8" Extreme : keeps
  RainfallTotal "1" *-- "0..1" Extreme : keeps
  RainfallTotal "1" --> "0..*" Reading : adds up
  WeatherReport --> RainfallTotal : shows
  WeatherCalculator ..> Reading : uses
  WeatherCalculator --> Trend : makes
  WeatherReport --> Reading : shows
  WeatherReport --> Trend : shows
  StationSettings "1" *-- "1" Units : holds
```

## Built as

The [weather hexagon](../../architecture/hexagons.md#weather). Data: [weather data](../../architecture/data/weather.md).

## Use cases here

All of them: UC-001 to UC-008. The station has one context, so it orchestrates every flow.
