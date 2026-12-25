# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

<!-- Kind: question | decision | action | risk | concern | limitation. A limitation's What also gives its impact,
     why it was accepted, the way out in steps, and when to revisit it. -->

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | The brief names four primary measurements but five quantities. Assumed wind speed and direction are one measurement, so 4 + 4 derived = 8 shown. Is a wind high or low taken on speed, with the direction at that moment? (REQ-001, REQ-002, REQ-003) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-002 | question | Is "the previous 24 hours" a rolling window, or since midnight? (REQ-002) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-003 | question | Over what period is a trend worked out, and is it shown as rising, falling or steady, or as a rate? (REQ-001) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-004 | question | What does the station show when a sensor fails, and what does it keep when the power goes? (REQ-001, REQ-002) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-005 | question | Does it run on a PC, a handheld, or must it run on both? (REQ-005) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-006 | question | Metric or imperial units, or the user's choice? (REQ-001, REQ-002) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-007 | question | Who uses the station, and where does it stand (home, farm, marina, school)? (REQ-001 to REQ-005) | none | | [note](../notes/2026-12-25-weather-station-brief.md) |
| OPEN-008 | question | The targets in NFR-001 to NFR-005 (2 s freshness, no missed tick, 0.5 °C, 3 key presses, once-a-second reads) are suggestions. Are they right? | none | | [weather monitoring](../requirements/weather-monitoring.md) |
| OPEN-009 | risk | Sampling every device and redrawing the display may not fit inside one 1/60 s tick on the target machine (NFR-002, NFR-005). Cheapest check: a timed proof of concept on the target. | none | | [product plan](../product/plan.md) |
| OPEN-010 | risk | Wind speed worked out from the cup counter may not be accurate enough without a per-boom factor (FR-001, FR-009). Cheapest check: run the real boom beside a reference anemometer. | none | | [product plan](../product/plan.md) |
| OPEN-011 | question | Anyone at the keypad can calibrate and set the clock. Should those be guarded, such as by a held key, so a watcher cannot change them by mistake? (FR-009, FR-010, FR-015) | none | | [access](../requirements/access.md) |
| OPEN-012 | question | The brief does not say which keys the keypad has. The key names in KeypadMode (HIGH, LOW, TEMP, PRES, HUM, WIND, MODE, UP, DOWN, ENTER, CANCEL) and the 10 s and 30 s time-outs are assumed. (FR-008 to FR-011, NFR-004) | none | | [KeypadMode](../ontology/weather/keypad-mode.md) |
| OPEN-013 | question | The Sensors' possible ranges are assumed: -40 to 60 °C, 870 to 1085 hPa, 0 to 100 %, 0 to 200 km/h. What are the real sensors' ranges? (FR-009, FR-012) | none | | [UC-004](../usecases/UC-004-calibrate-a-sensor/README.md) |
| OPEN-014 | question | Which rainfall does the display show: the last 24 hours rolling (assumed, like the extremes), since midnight, or since someone reset it? (FR-017, FR-018) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-015 | question | What is the rainfall's "highest value over the last 24 hours"? Assumed: the highest rain rate, the rain in any 60 minutes, with the time it happened; no low, since a low of rainfall is always nothing. (FR-019, FR-020) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-016 | question | Inches or millimetres on their own switch, or with the metric or imperial choice the station already has (assumed)? (FR-011) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-017 | question | The keypad is given hardware (CTX-009). Is there a key for rain? A `RAIN` key is assumed, as the other key names are (OPEN-012). (FR-020, FR-009, FR-015, NFR-004) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-018 | risk | A blocked funnel or a stuck bucket gives no tips, which looks like a dry day: the station shows 0.0 mm, not missing, and the start-up check passes as long as the counter answers. Cheapest check: ask whether the gauge reports a fault; otherwise the maintainer cleans it on a schedule. (FR-016, FR-012, FR-014) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-019 | question | The gauge is not heated (assumed): snow and ice are not measured until they melt, and then count late. Is snowfall out of scope (assumed), or is a heated gauge needed? (FR-016, CTX-014) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-020 | question | NFR-006 says adding a sensor changes only its adapter and one line of configuration. The rain gauge is a new kind of measurement and changes the core too (RainfallTotal, RULE-009, RULE-010, the WeatherReport). Should NFR-006 say it holds for a device of a kind already modelled? (NFR-006) | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |
| OPEN-021 | question | The rain gauge's figures are suggestions: up to 2 tips a second counted (NFR-008), a possible range of 0 to 2 tips in a second, so more is out of range (Sensor), a Calibration factor of 0.8 to 1.2 (RULE-008), the calibration time-out counted from the last tip or key, and at most a minute of rain lost in a power cut (FR-021). Are they right? | none | | [rainfall note](../notes/2026-12-25-rainfall-change-request.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
