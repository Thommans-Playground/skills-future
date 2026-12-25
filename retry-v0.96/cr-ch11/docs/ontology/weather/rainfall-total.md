---
name: RainfallTotal
context: weather
type: aggregate-root
status: draft
life_out: [make, remove]
definition: "The rain that fell over the previous 24 hours, rolling, from the rain gauge's tips, with the highest rain rate in that time and when it happened."
aliases: [24-hour rainfall, rain total]
not_to_be_confused_with:
  - { name: DailyExtremes, because: "DailyExtremes keeps the highs and lows of the four primaries; RainfallTotal keeps an amount that adds up, and only a high" }
  - { name: Calibration, because: "water poured to calibrate the gauge is never rain (RULE-010)" }
relations:
  - { verb: keeps, to: Extreme, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: adds up, to: Reading, from_count: "1", to_count: "0..*" }
attributes:
  - { name: window, type: "the rain of each minute of the last 24 hours, in mm, 1,440 entries", required: true }
  - { name: total, type: "mm, the sum of the window", required: true }
  - { name: rateHigh, type: "Extreme: the highest rain rate in the window, in mm/h, with its time; none before any rain", required: false }
sources: [FR-016, FR-017, FR-019, FR-020, FR-021]
open_questions: ["OPEN-014: which rainfall is shown", "OPEN-015: what the rainfall high is", "OPEN-018: a blocked gauge looks like a dry day"]
---

# RainfallTotal

One for the station. Each rainfall Reading (the rain of one second, from the tips counted in it) is added to the minute
it fell in; minutes older than 24 hours fall out. The total is the sum of what is left, and the **rain rate** at a
minute is the rain of the 60 minutes up to it, in mm/h; the high is the highest rain rate left in the window (RULE-009).
It is kept in the NonVolatileStore, saved whole once a minute, so a power cut loses at most a minute of rain (FR-021).

## Built as

Kept in record `ws_rainfall` of the [weather data](../../architecture/data/weather.md); its rules live in the core of the
[weather hexagon](../../architecture/hexagons.md#weather).

## Life left out

- **Make:** nobody makes it; it exists, empty, from the first start (UC-007 1a) and fills as UC-001 samples the gauge.
- **Remove:** resetting the total by hand is out of scope (assumed, in the requirements' Asked table): it empties itself
  as rain ages.
- **See** is in: UC-002 shows the total and UC-003 looks up the high.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | The window, its total and its high must stay consistent in one save | part of DailyExtremes: that keeps a high and a low of each primary's Readings; rain adds up and has no low, so its rules differ (RULE-009 against RULE-003) | WMO practice reports precipitation as an amount over a period, not a high and low |
| Window by the minute | the rain of each minute | One entry a minute bounds the record at 1,440 entries whatever the rain, and a 60-minute rate rolls a minute at a time | each tip with its time: heavy rain makes the record grow without a bound | common practice for tipping-bucket loggers |
| A rate high, not a total high | the highest rain in any 60 minutes | The total over 24 hours only grows inside its own window, so its "high" says nothing new; how hard it rained does (OPEN-015) | the highest 24-hour total: the same number as the total most of the time | rain intensity in mm/h, as meteorological services report it |
