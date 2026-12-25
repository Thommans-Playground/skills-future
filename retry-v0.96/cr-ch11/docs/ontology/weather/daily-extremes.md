---
name: DailyExtremes
context: weather
type: aggregate-root
status: approved
life_out: [make, remove]
definition: "The highest and lowest Reading of each primary MeasurementKind over the previous 24 hours, rolling, with when each happened."
aliases: [24-hour highs and lows]
not_to_be_confused_with: []
relations:
  - { verb: keeps, to: Extreme, from_count: "1", to_count: "8", kind: composition }
attributes:
  - { name: window, type: "the Readings of the last 24 hours, per primary", required: true }
  - { name: extremes, type: "Extreme per primary, high and low", required: true }
sources: [FR-006, FR-008, FR-013]
open_questions: []
---

# DailyExtremes

One for the station. Each new Reading of a primary goes in; Readings older than 24 hours fall out; the high and the low
are whatever remains highest and lowest (RULE-003). It is kept in the NonVolatileStore so a power cut does not lose it
(FR-013).

## Built as

Kept in record `ws_daily_extremes` of the [weather data](../../architecture/data/weather.md); its rules live in the core of the
[weather hexagon](../../architecture/hexagons.md#weather).

## Life left out

- **Make:** nobody makes it; it exists, empty, from the first start (UC-007 1a) and fills as UC-001 samples.
- **Remove:** clearing the 24-hour history by hand is out of scope (assumed, in the requirements' Asked table): it would lose the extremes, and the window empties itself as Readings age.
- **See** is in: UC-003 looks up an Extreme. The life check reads "look up" as no move, so its hint about seeing stays.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | The window and its extremes must stay consistent in one save | part of Sensor: the extremes would be lost when a Sensor is replaced, and a wind high needs the direction Sensor too | WMO practice of daily maximum and minimum, though over a rolling window here |
| Keeps the window, not only the extremes | the Readings of the last 24 hours | When the high falls out of the window, the next highest must be known | extremes only: they cannot roll | common practice for a rolling maximum |
