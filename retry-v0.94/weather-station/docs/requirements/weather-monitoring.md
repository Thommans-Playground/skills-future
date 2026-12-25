# Weather monitoring

Lets a person read the local weather at a glance, ask for the day's highs and lows, and keep the station accurate.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall measure temperature, barometric pressure, humidity, wind speed and wind direction on its own, without anyone acting. | Must | Approved | REQ-001, CTX-008 |
| FR-002 | The system shall derive the wind chill from the current temperature and wind speed. | Must | Approved | REQ-001 |
| FR-003 | The system shall derive the dew point from the current temperature and humidity. | Must | Approved | REQ-001 |
| FR-004 | The system shall derive the temperature trend and the barometric pressure trend as rising, steady or falling over the previous 3 hours. | Must | Approved | REQ-001 |
| FR-005 | The system shall keep the current time and date. | Must | Approved | REQ-002, CTX-006 |
| FR-006 | The system shall keep, for each of the four primary measurements, the highest and the lowest value over the previous 24 hours as a rolling window, with the time each happened. | Must | Approved | REQ-002, CTX-008 |
| FR-007 | The system shall show all eight measurements and the time and date together, at all times. | Must | Approved | REQ-002 |
| FR-008 | When the user asks on the keypad for the 24-hour high or low of one primary measurement, the system shall show that value and the time it happened. | Must | Approved | REQ-003 |
| FR-009 | The system shall let the maintainer calibrate a sensor against a known reference value, so that later readings from it are corrected. | Must | Approved | REQ-004 |
| FR-010 | The system shall let the maintainer set the time and date. | Must | Approved | REQ-004 |
| FR-011 | The system shall let the user choose metric or imperial units for every value shown. | Should | Approved | REQ-006 |
| FR-012 | If a sensor gives no reading or a reading outside its possible range, then the system shall show that measurement, and every derived value that needs it, as missing. | Should | Approved | REQ-007 |
| FR-013 | The system shall keep the 24-hour extremes, the calibrations and the chosen units through a loss of power. | Should | Approved | REQ-008, CTX-010 |
| FR-014 | When it starts, the system shall check that each sensor answers and show each one that does not as missing. | Could | Approved | REQ-009, CTX-011 |
| FR-015 | When a sensor is replaced, the system shall let the maintainer clear that sensor's calibration. | Should | Approved | REQ-010 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Freshness | Every measurement shown is less than 2 s older than the sensor value it came from (suggestion, OPEN-008) | System test with simulated sensors and a controlled clock: change a sensor value, read the display 2 s later | Must | Approved | REQ-002, CTX-003 |
| NFR-002 | Time budget | The work of every 1/60 s tick finishes before the next tick: no tick is missed in one hour of running (suggestion, OPEN-008) | Timing test on the target machine with every sensor and the display attached, counting missed ticks | Must | Approved | REQ-001, CTX-003 |
| NFR-003 | Accuracy of derived values | Wind chill and dew point are within 0.5 °C of the reference formulas for the same inputs, across the sensors' ranges (suggestion, OPEN-008) | Unit test against a table of reference values | Must | Approved | REQ-001, CTX-012 |
| NFR-005 | Sampling rate | Temperature, pressure, humidity and wind direction are each read at least once a second; wind speed is worked out from the cup pulses counted over each second; the keypad is read on every tick (suggestion, OPEN-008) | Integration test with simulated devices, counting reads per device over 60 s | Must | Approved | REQ-001, CTX-003, CTX-004 |
| NFR-004 | Ease of lookup | A 24-hour high or low is on screen within 3 key presses from the normal display (suggestion, OPEN-008) | Acceptance test counting key presses for each primary, high and low | Should | Approved | REQ-003, CTX-013 |

## Requests

### REQ-001: Measure the weather and derive what follows from it

Asked in the brief (author unknown), filed 2026-12-25 from [the brief note](../notes/2026-12-25-weather-station-brief.md).

> The station measures wind speed and direction, temperature, barometric pressure and humidity on its own, and
> derives wind chill, dew point, the temperature trend and the barometric pressure trend from them.

**Story:** As a person watching the weather, I want the station to measure and work out the weather by itself, so
that I can read it without taking readings or doing sums **(assumed)**.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Wind chill is only meaningful in cold and wind; outside that it equals the temperature | us, from the usual wind chill formula, unverified | adopted | AC-002-03 |
| Dew point by the Magnus approximation | us, unverified | adopted | AC-002-04 |
| A trend is steady when the change over 3 hours is small (threshold unknown, OPEN-003) | us | adopted | AC-002-05 |
| Wind direction shown as one of 16 compass points | brief | adopted | AC-003-02 |

### REQ-002: Keep the time, the 24-hour extremes, and show everything at once

Asked in the brief (author unknown), filed 2026-12-25 from [the brief note](../notes/2026-12-25-weather-station-brief.md).

> The station knows the current time and date, keeps the highest and lowest value of each of the four primary
> measurements over the previous 24 hours, and a display shows all eight measurements and the time and date all the
> time.

**Story:** As a person watching the weather, I want every measurement and the time on one screen at all times, so that
one glance tells me the weather now **(assumed)**.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A low at 05:10 yesterday drops out of the window at 05:10 today | us | adopted | AC-001-06 |
| A wind high is the highest speed, shown with the direction at that moment (OPEN-001) | us | adopted | AC-001-09 |
| Two equal highs: the later one is kept | us | adopted | AC-001-07 |

### REQ-003: Ask for a 24-hour high or low on the keypad

Asked in the brief (author unknown), filed 2026-12-25 from [the brief note](../notes/2026-12-25-weather-station-brief.md).

> With a keypad, the user asks for the 24-hour high or low of one primary measurement, and sees it with the time it
> happened.

**Story:** As a person watching the weather, I want to call up the day's high or low of a measurement and when it
happened, so that I know how cold, windy or humid it got overnight **(assumed)**.

### REQ-004: Calibrate the sensors and set the clock

Asked in the brief (author unknown), filed 2026-12-25 from [the brief note](../notes/2026-12-25-weather-station-brief.md).

> The user can calibrate the sensors against known values, and set the time and date.

**Story:** As the person who looks after the station, I want to correct a sensor against a known value and set the
clock, so that the readings and their times can be trusted **(assumed)**.

### REQ-005: Add or replace sensors and devices without disturbing the rest

Asked in the brief (author unknown), filed 2026-12-25 from [the brief note](../notes/2026-12-25-weather-station-brief.md).

> Sensors and devices can be added or replaced without disturbing the rest of the software.

**Story:** As the person who looks after the station, I want to fit a new or different sensor or display without the
rest changing, so that a broken or better part is a small job **(assumed)**.

### REQ-006: Choose the units

Suggested in the [product plan](../product/plan.md) (assistant), 2026-12-25, because the brief names no units
(OPEN-006). Not yet confirmed by anyone.

> The user chooses whether values are shown in metric or imperial units.

**Story:** As a weather watcher, I want the values in the units I think in, so that I read them without converting
**(assumed)**.

### REQ-007: Show a failed sensor as missing

Suggested in the [product plan](../product/plan.md) (assistant), 2026-12-25, from OPEN-004. Not yet confirmed by
anyone.

> When a sensor fails, the station shows its measurement as missing rather than a wrong value.

**Story:** As a weather watcher, I want to see when a value cannot be trusted, so that I never act on a wrong reading
**(assumed)**.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Humidity sensor fails: humidity and dew point show as missing, the rest carry on | us | adopted | AC-002-07 |
| A failed sensor's missing value is not counted in the 24-hour extremes | us | adopted | AC-001-08 |

### REQ-008: Keep the day's data through a power loss

Suggested in the [product plan](../product/plan.md) (assistant), 2026-12-25, from OPEN-004. Not yet confirmed by
anyone.

> When the power goes and comes back, the station still has the 24-hour extremes and its settings.

**Story:** As a weather watcher, I want a power cut not to wipe the night's low, so that I can still look it up in the
morning **(assumed)**.

### REQ-009: Check the sensors at start-up

Suggested in the [product plan](../product/plan.md) (assistant), 2026-12-25. Not yet confirmed by anyone.

> When the station starts, it checks each sensor and shows which do not answer.

**Story:** As the maintainer, I want to know at power-on which sensor is dead, so that I fix it before trusting the
readings **(assumed)**.

### REQ-010: Look after the station

From the "who runs it" question in requirements (assistant), 2026-12-25. Not yet confirmed by anyone.

> Someone installs the station, calibrates it, sets its clock and replaces failed sensors; when a sensor is replaced,
> its old calibration no longer applies.

**Story:** As the maintainer, I want to start a replaced sensor without the old one's correction, so that its readings
are not skewed by a correction meant for another sensor **(assumed)**.

## Out of scope

- Clearing the 24-hour history by hand (assumed out, see Asked).
- Resetting every setting to its default (assumed out, see Asked).
- Backups, restores and logs: the station keeps nothing beyond 24 hours and its settings (assumed, see Asked).
- Forecasts, alarms, history beyond 24 hours, sending data elsewhere.

## Asked

No one could be asked; each answer is the recommended one, marked as assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Is a wind high or low taken on speed, with the direction at that moment? | yes | assumed: yes → CTX-008, FR-006, OPEN-001 |
| 2026-12-25 | Rolling 24 hours, or since midnight? | rolling | assumed: rolling → FR-006 |
| 2026-12-25 | How is a trend shown, and over what period? | rising, steady or falling over 3 hours | assumed: rising, steady or falling over 3 hours → FR-004, OPEN-003 |
| 2026-12-25 | Units: metric, imperial or the user's choice? | the user's choice | assumed: the user's choice → FR-011 |
| 2026-12-25 | What is shown when a sensor fails? | the value and what depends on it as missing | assumed: shown as missing → FR-012 |
| 2026-12-25 | What survives a power loss? | extremes, calibrations and units | assumed: extremes, calibrations and units → FR-013 |
| 2026-12-25 | Time budget: how often is each input read, and how long may a tick's work take? | each sensor once a second; a tick's work inside the tick | assumed: as recommended → NFR-002, NFR-005 |
| 2026-12-25 | Who runs it: who starts, stops, backs up, keeps logs, is told of failures? | a maintainer; power starts it; no backups or logs; failures shown on the display | assumed: as recommended → FR-014, FR-015, CTX-011 |
| 2026-12-25 | May anyone clear the 24-hour history? | no | assumed: no → left out: nobody asked for it, and it would lose the extremes |
| 2026-12-25 | May anyone reset the settings to their defaults? | no | assumed: no → left out: clearing one sensor's calibration (FR-015) covers the real need |
| 2026-12-25 | Limits: how far may a calibration move a reading? | within the sensor's possible range | assumed: within the sensor's range → example |
| 2026-12-25 | Are the numbers in NFR-001 to NFR-005 right? | suggestions, to confirm | assumed: kept as suggestions → OPEN-008 |

## Open questions

- OPEN-001: which value a wind high or low is taken on
- OPEN-002: rolling 24 hours or since midnight
- OPEN-003: trend period and how a trend is shown
- OPEN-004: sensor failure and power loss
- OPEN-005: PC, handheld or both
- OPEN-006: units
- OPEN-007: who uses it, and where
- OPEN-008: confirm the suggested targets in NFR-001 to NFR-005
