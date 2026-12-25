# Weather

The station measures, derives, keeps and shows the weather; the user and the maintainer look after it.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall read the temperature, barometric pressure and humidity sensors at a set interval (OPEN-002; suggested: every second). | Must | Approved | REQ-001 |
| FR-002 | The system shall measure the wind direction as one of 16 compass points from the vane. | Must | Approved | REQ-001 |
| FR-003 | The system shall work out the wind speed from the cup counter's turns, averaged over a set period (OPEN-004; suggested: 3 seconds). | Must | Approved | REQ-001 |
| FR-004 | The system shall derive the wind chill from the temperature and the wind speed. | Must | Approved | REQ-002 |
| FR-005 | The system shall derive the dew point from the temperature and the humidity. | Must | Approved | REQ-002 |
| FR-006 | The system shall derive the temperature trend and the pressure trend over a set period, each shown as rising, steady or falling (OPEN-003; suggested: 3 hours). | Must | Approved | REQ-002 |
| FR-007 | The system shall keep the highest and lowest value of each primary measurement over the previous 24 hours, with the time of each (OPEN-006). | Must | Approved | REQ-003 |
| FR-008 | The system shall show all eight measurements and the current time and date on the display at all times, redrawn at a set interval. | Must | Approved | REQ-004 |
| FR-009 | The system shall show, when the user asks on the keypad, the 24-hour high or low of one primary measurement with its time, then return to the usual display. | Must | Approved | REQ-005 |
| FR-010 | The system shall let the user calibrate a sensor by entering the true value of what it is reading now; later readings are corrected by it (OPEN-005). | Must | Approved | REQ-006 |
| FR-011 | The system shall let the user set the current time and date. | Must | Approved | REQ-007 |
| FR-012 | The system shall let the user choose the units shown for temperature, pressure and wind speed (OPEN-001). | Should | Approved | REQ-004 |
| FR-013 | The system shall show a measurement that has no good reading, from a failed or out-of-range sensor, as missing, and so each derived measurement that needs it (OPEN-007). | Must | Approved | REQ-010 |
| FR-014 | The system shall keep its calibrations, settings and 24-hour history when power is lost (OPEN-005, OPEN-006). | Should | Approved | REQ-010 |
| FR-015 | The system shall check, when it starts, which sensors and devices answer, and show any that do not (asked: who runs it). | Should | Approved | REQ-009 |
| FR-016 | The system shall let the maintainer clear a sensor's calibration back to none, after replacing the sensor. | Should | Approved | REQ-009 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Modifiability | adding a new kind of sensor or replacing a device changes only its adapter and the start-up wiring | add a fake sensor kind in a test; the change touches only those files | Must | Approved | REQ-008 |
| NFR-002 | Timeliness | the display shows readings no older than 2 seconds (suggestion) | a test with a fixed clock and a fake display | Must | Approved | REQ-004 |
| NFR-003 | Correctness of derived values | wind chill and dew point within 0.5 degrees of the standard formulas' values (assumed: the North American wind chill formula and the Magnus dew point formula) | table-driven tests from published values | Must | Approved | REQ-002 |
| NFR-004 | Platform | runs on a PC or a handheld, driven by a timer every 1/60 second | the product owner confirms the target | Must | Approved | REQ-008 |
| NFR-005 | Ease of use | a first-time user finds a 24-hour high or low within 3 key presses | a hallway test with 5 people | Should | Approved | REQ-005 |

## Requests

### REQ-001: Measure the weather

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> The station measures wind speed and direction, temperature, barometric pressure and humidity, on its own.

**Story:** As a weather watcher, I want the conditions measured without doing anything, so that I see the weather where I am.

### REQ-002: Derive what people feel

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> It derives wind chill, dew point, and the temperature and pressure trends.

**Story:** As a weather watcher, I want wind chill, dew point and trends, so that I know how it feels and where it is heading.

### REQ-003: Keep the day's extremes

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> It reports the highest and lowest of each primary measurement over the previous 24 hours, with the time of each.

**Story:** As a weather watcher, I want each measurement's high and low for the last day, so that I know how cold it got overnight.

### REQ-004: Show everything at a glance

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> Its display shows all eight measurements and the time and date, all the time.

**Story:** As a weather watcher, I want everything on the display at once, so that I need not press anything to see the weather.

### REQ-005: Ask for a high or low

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> The user asks, on the keypad, for one primary measurement's 24-hour high or low.

**Story:** As a weather watcher, I want to call up a high or low with its time, so that I can check one figure quickly.

### REQ-006: Calibrate the sensors

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> The user calibrates the sensors against known values.

**Story:** As a weather watcher, I want to correct a sensor against a known value, so that the readings are right.

### REQ-007: Set the time and date

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> The user sets the time and date.

**Story:** As a weather watcher, I want to set the clock, so that the highs and lows carry the right times.

### REQ-008: Change devices without rewriting

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> Sensors and devices can be added or replaced without changing the rest of the software.

**Story:** As a product owner, I want new sensors and devices to fit without touching the rest, so that the station can grow and survive part changes.

### REQ-009: Keep the station running

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> Asked in requirements: who installs, starts and maintains the station, and replaces a sensor?

**Story:** As a maintainer, I want to see which devices answer and to reset a replaced sensor, so that a fault is found and fixed without guesswork.

### REQ-010: Survive faults

Asked by the product owner, 2026-12-25. From the [brief](../notes/2026-12-25-weather-station-brief.md).

> Asked in requirements: what happens when a sensor fails or power is lost?

**Story:** As a weather watcher, I want the station to show what it does not know and remember what it did, so that I am never shown a wrong figure as if it were right.

## Assumed

Suggested figures stand until the product owner gives others: read every second, wind averaged over 3 seconds,
trends over 3 hours, a rolling 24 hours. They are open items, not facts.
