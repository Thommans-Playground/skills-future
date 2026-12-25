---
name: StationSettings
context: weather
type: aggregate-root
status: approved
life_out: [make, remove]
definition: "The station's choices that outlive a power cut: the chosen Units."
aliases: [settings]
not_to_be_confused_with: []
relations:
  - { verb: holds, to: Units, from_count: "1", to_count: "1", kind: composition }
attributes:
  - { name: units, type: Units, required: true }
sources: [FR-011, FR-013]
open_questions: []
---

# StationSettings

One for the station, kept in the NonVolatileStore. Starts as metric at first power-on. Calibrations live with each
Sensor, and the time with the Clock, so neither is here.

## Built as

Kept in record `ws_station_settings` of the [weather data](../../architecture/data/weather.md); its rules live in the core of the
[weather hexagon](../../architecture/hexagons.md#weather).

## Life left out

- **Make:** it exists from the first start, with metric Units (UC-007 1a).
- **Remove:** resetting the settings to their defaults is out of scope (assumed, in the requirements' Asked table); choosing units again (UC-006) covers the need.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Saved on its own, independent of readings | part of DailyExtremes: unrelated data saved together for no reason | VBench only |
