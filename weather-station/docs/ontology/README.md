# Ontology

One name for each concept, and how they relate. The YAML in each file is the record.

## Context map

```mermaid
flowchart LR
  D["devices: sensors, clock, keypad, display"]:::ext -- "raw values, keys · ACL" --> W["weather (core)"]
  W -- "weather report" --> D
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| devices | weather | anti-corruption layer | raw values, key presses, the time | each device's adapter |
| weather | devices | published language | the weather report | the display adapter |

## Roles and delegation

Asked (VBench's roles and delegation question). One person may be both the weather watcher and the maintainer: the
maintainer's actions sit behind their own keys, not a sign-in. Nobody acts for another. A "one" that could be several:
one sensor of each kind, and one display (OPEN-009).

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [Sensor](weather/sensor.md) | weather | aggregate-root | one measuring device, its calibration and state |
| [Calibration](weather/calibration.md) | weather | value-object | the correction for a sensor |
| [Reading](weather/reading.md) | weather | value-object | one corrected value, or none |
| [DailyExtremes](weather/daily-extremes.md) | weather | aggregate-root | a measurement's 24-hour high and low |
| [Trend](weather/trend.md) | weather | value-object | rising, steady or falling |
| [DerivedMeasures](weather/derived-measures.md) | weather | domain-service | wind chill, dew point, trends |
| [WeatherReport](weather/weather-report.md) | weather | value-object | what the display shows at one moment |
| [StationSettings](weather/station-settings.md) | weather | aggregate-root | the units shown |
| [SensorDevice](devices/sensor-device.md) | devices | external-system | the hardware behind a sensor |
| [Clock](devices/clock.md) | devices | external-system | the hardware clock |
| [Display](devices/display.md) | devices | external-system | the LCD display |
| [Keypad](devices/keypad.md) | devices | external-system | the keys |
