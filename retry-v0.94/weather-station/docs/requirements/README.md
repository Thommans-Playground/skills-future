# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.
Read them against [the system context](context.md); [access](access.md) says who may do what.

## [Weather monitoring](weather-monitoring.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Measure the four primaries and wind direction on its own | Must | Draft |
| FR-002 | Derive wind chill | Must | Draft |
| FR-003 | Derive dew point | Must | Draft |
| FR-004 | Derive temperature and pressure trends | Must | Draft |
| FR-005 | Keep the time and date | Must | Draft |
| FR-006 | Keep rolling 24-hour highs and lows with their times | Must | Draft |
| FR-007 | Show all eight and the time, always | Must | Draft |
| FR-008 | Keypad high or low with its time | Must | Draft |
| FR-009 | Calibrate a sensor | Must | Draft |
| FR-010 | Set the time and date | Must | Draft |
| FR-011 | Choose units | Should | Draft |
| FR-012 | Show a failed sensor as missing | Should | Draft |
| FR-013 | Keep data through a power loss | Should | Draft |
| FR-014 | Check the sensors at start-up | Could | Draft |
| FR-015 | Clear a replaced sensor's calibration | Should | Draft |
| NFR-001 | Values under 2 s old | Must | Draft |
| NFR-002 | Each tick's work inside the tick | Must | Draft |
| NFR-003 | Derived values within 0.5 °C | Must | Draft |
| NFR-004 | High or low within 3 key presses | Should | Draft |
| NFR-005 | Each input read once a second | Must | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-006 | A device swap touches only its adapter | Must | Draft |
| NFR-007 | Same core on PC and handheld | Should | Draft |
