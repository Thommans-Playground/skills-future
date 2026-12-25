# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. All of it is **draft**: nobody
has agreed it yet.

## Context map

One bounded context, [weather](weather/README.md), with six devices around it. Every device is upstream (the hardware
decides its own format) and is translated at the edge by its own adapter.

```mermaid
flowchart LR
  subgraph Ours["Weather station software"]
    W["weather (core)"]
  end
  SH["SensorHardware"]:::ext
  CL["Clock"]:::ext
  TI["Timer"]:::ext
  KP["Keypad"]:::ext
  DI["Display"]:::ext
  NV["NonVolatileStore"]:::ext
  SH -- "raw values and tips · anti-corruption layer" --> W
  CL -- "time and date · anti-corruption layer" --> W
  TI -- "ticks · anti-corruption layer" --> W
  KP -- "key presses · anti-corruption layer" --> W
  DI -- "draws what weather says · anti-corruption layer" --- W
  NV -- "saved state · anti-corruption layer" --- W
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| SensorHardware | weather | anti-corruption layer | raw values, cup pulses, vane position, bucket tips | one sensor adapter per kind of device |
| Clock | weather | anti-corruption layer | time and date | the clock adapter |
| Timer | weather | anti-corruption layer | a tick every 1/60 s | the tick adapter |
| Keypad | weather | anti-corruption layer | key presses | the keypad adapter |
| Display | weather | anti-corruption layer | (weather tells it what to draw) | the display adapter |
| NonVolatileStore | weather | anti-corruption layer | saved extremes, rainfall, calibrations, settings | the store adapter |

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [Sensor](weather/sensor.md) | weather | aggregate-root | One measuring device as the software knows it: kind, calibration, state |
| [Calibration](weather/calibration.md) | weather | value-object | The offset a Sensor applies, or the rain gauge's factor, from a known reference value |
| [Reading](weather/reading.md) | weather | value-object | One corrected value at one moment, or missing |
| [MeasurementKind](weather/measurement-kind.md) | weather | value-object | Which of the ten things is measured or derived |
| [DailyExtremes](weather/daily-extremes.md) | weather | aggregate-root | The rolling 24-hour highs and lows of the four primaries |
| [RainfallTotal](weather/rainfall-total.md) | weather | aggregate-root | The rolling 24-hour rainfall and its highest rain rate |
| [Extreme](weather/extreme.md) | weather | value-object | One high or low, or the highest rain rate, with when it happened |
| [Trend](weather/trend.md) | weather | value-object | Rising, steady or falling over 3 hours |
| [WeatherReport](weather/weather-report.md) | weather | value-object | The nine values and the time, as shown |
| [WeatherCalculator](weather/weather-calculator.md) | weather | domain-service | Works out wind chill, dew point and the trends |
| [StationSettings](weather/station-settings.md) | weather | aggregate-root | The chosen Units, kept through a power cut |
| [Units](weather/units.md) | weather | value-object | Metric or imperial, rainfall included, for showing only |
| [KeypadMode](weather/keypad-mode.md) | weather | value-object | What the keys mean right now: the one keypad controller |
| [SensorHardware](weather/sensor-hardware.md) | weather | external-system | The physical sensors, wind boom and rain gauge |
| [Clock](weather/clock.md) | weather | external-system | The hardware clock |
| [Timer](weather/timer.md) | weather | external-system | The 1/60 s interrupt |
| [Keypad](weather/keypad.md) | weather | external-system | The keys |
| [Display](weather/display.md) | weather | external-system | The LCD |
| [NonVolatileStore](weather/non-volatile-store.md) | weather | external-system | Storage that survives a power cut |

## Events

None cross a boundary: the station is one context. Signals come in from the devices, in their own words: `tick` from
the Timer, `key_pressed` from the Keypad, `power_on` at start-up. Each is a row in the routing table of the
[hexagon](../architecture/hexagons.md).

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](weather/RULE-001-calibration-corrects-each-reading.md) | weather | A Reading equals the raw value plus its Sensor's Calibration offset; the rain gauge's, the raw value times its factor |
| [RULE-002](weather/RULE-002-missing-in-missing-out.md) | weather | No value or out of range is missing, and so is everything derived from it |
| [RULE-003](weather/RULE-003-extremes-cover-a-rolling-day.md) | weather | Extremes are over exactly the previous 24 hours; ties keep the later |
| [RULE-004](weather/RULE-004-wind-chill-formula.md) | weather | Wind chill by the standard index, at 10 °C or below and wind above 4.8 km/h |
| [RULE-005](weather/RULE-005-dew-point-formula.md) | weather | Dew point by the Magnus approximation |
| [RULE-006](weather/RULE-006-trend-over-three-hours.md) | weather | A Trend compares now with 3 hours ago against a threshold |
| [RULE-007](weather/RULE-007-kept-in-si-shown-in-units.md) | weather | Kept in SI units, converted only to be shown |
| [RULE-008](weather/RULE-008-calibration-stays-in-range.md) | weather | A reference value must be inside the Sensor's range; a rain gauge factor needs tips and must be 0.8 to 1.2 |
| [RULE-009](weather/RULE-009-rainfall-adds-up-over-a-rolling-day.md) | weather | Rainfall is summed over exactly the previous 24 hours; its high is the highest 60-minute rain rate |
| [RULE-010](weather/RULE-010-poured-water-is-not-rain.md) | weather | Tips while the rain gauge is being calibrated are not rain |

## Clashes found

- "measurement" meant both the kind (temperature) and the value (21.4 °C): split into MeasurementKind and Reading.
- "the user" calibrates in the brief, but requirements name a maintainer: kept as two roles one person may hold
  ([access](../requirements/access.md)), no clash with any FR.
- The brief's "four primary" against five quantities: settled as wind being one (CTX-008), still open as OPEN-001.
- Rainfall (CR-001) "as with the other readings" against a high and a low of a primary: rainfall is kept out of the
  primaries, with a total and a rate high (RainfallTotal, RULE-009); still open as OPEN-015.

## Asked

No one could be asked; each answer is the recommended one, marked as assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | One bounded context, or split readings from settings? | one context | assumed: one context |
| 2026-12-25 | Can one person be both watcher and maintainer? | yes | assumed: yes |
| 2026-12-25 | Can someone act for another (delegation)? | no: nothing personal to act on | assumed: no |
| 2026-12-25 | One Sensor per measurement kind, or could there be several (indoor and outdoor)? | one | assumed: one, so Sensor measures "1" MeasurementKind and each kind has one Sensor |
| 2026-12-25 | Is a calibration one offset, or offset and gain? | one offset | assumed: one offset (OPEN-010 may change it for wind) |
| 2026-12-25 | Agree the concepts and rules? | yes | not asked: left as draft |
| 2026-12-25 | CR-001: keep rainfall in DailyExtremes, or its own aggregate? | its own, RainfallTotal | assumed: its own |
| 2026-12-25 | CR-001: calibrate the rain gauge by an offset or a factor? | a factor | assumed: a factor |
| 2026-12-25 | CR-001: is water poured to calibrate counted as rain? | no | assumed: no (RULE-010) |
