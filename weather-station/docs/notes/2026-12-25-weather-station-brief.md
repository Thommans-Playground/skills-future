---
uid: 01a2ab51-b8f2-7f55-a7e5-27eda285f063
type: note
date: 2026-12-25
with: [product owner]
about: Brief for a weather monitoring station
---

# Weather station brief

## As restated

1. The station measures wind speed and direction, temperature, barometric pressure and humidity, on its own.
2. It derives wind chill, dew point, and the temperature and pressure trends.
3. It reports the highest and lowest of each primary measurement over the previous 24 hours, with the time of each.
4. Its display shows all eight measurements and the time and date, all the time.
5. The user asks, on the keypad, for one primary measurement's 24-hour high or low.
6. The user calibrates the sensors against known values.
7. The user sets the time and date.
8. Sensors and devices can be added or replaced without changing the rest of the software.
9. Context: a PC or handheld, a clock, remote sensors, a wind boom (16-point vane, cup counter), a keypad, an LCD
   display, a timer every 1/60 second.

## To check

- **Vague:** units (item 1): Celsius or Fahrenheit, hPa or inches, km/h or mph? Unsettled: OPEN-001.
- **Vague:** how often each sensor is read and the display redrawn (items 1, 4). Unsettled: OPEN-002.
- **Vague:** "trend" (item 2): over what time, and shown how? Unsettled: OPEN-003.
- **Vague:** wind speed from a counter (items 1, 9): averaged over what time? Gusts? Unsettled: OPEN-004.
- **Loose end:** calibration (item 6): against one known value or two? Kept after power is lost? Unsettled: OPEN-005.
- **Loose end:** "previous 24 hours" (item 3): a rolling day, or since midnight? Kept after a restart? Unsettled: OPEN-006.
- **Missing:** a sensor that fails or reads nonsense: what does the display show? Unsettled: OPEN-007.
- **Missing:** who installs, maintains and restarts the station, and replaces a sensor. Unsettled: OPEN-008.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | File the brief as a note, 8 requests, the context and 8 open items? | file it | file it (the user asked for a full Plan run on chapter 11) |

| 2026-12-25 | Who runs it? | a maintainer who installs, restarts and replaces sensors | assumed, as recommended → REQ-009, FR-015, FR-016 |
| 2026-12-25 | Approve FR-001 to FR-016 and NFR-001 to NFR-005? | approve all | approve all |

## Impact

No records existed to compare with. Nothing checked.
