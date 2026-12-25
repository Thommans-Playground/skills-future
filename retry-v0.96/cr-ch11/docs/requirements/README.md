# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.
Read them against [the system context](context.md); [access](access.md) says who may do what.

## [Weather monitoring](weather-monitoring.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Measure the four primaries and wind direction on its own | Must | Approved |
| FR-002 | Derive wind chill | Must | Approved |
| FR-003 | Derive dew point | Must | Approved |
| FR-004 | Derive temperature and pressure trends | Must | Approved |
| FR-005 | Keep the time and date | Must | Approved |
| FR-006 | Keep rolling 24-hour highs and lows with their times | Must | Approved |
| FR-008 | Keypad high or low with its time | Must | Approved |
| FR-009 | Calibrate a sensor | Must | Approved |
| FR-010 | Set the time and date | Must | Approved |
| FR-011 | Choose units | Should | Approved |
| FR-012 | Show a failed sensor as missing | Should | Approved |
| FR-013 | Keep data through a power loss | Should | Approved |
| FR-014 | Check the sensors at start-up | Could | Approved |
| FR-015 | Clear a replaced sensor's calibration | Should | Approved |
| FR-016 | Measure the rainfall from the gauge's tips | Must | Draft |
| FR-017 | Keep the rolling 24-hour rainfall | Must | Draft |
| FR-018 | Show all nine and the time, always (replaces FR-007) | Must | Draft |
| FR-019 | Keep the 24-hour highest rain rate with its time | Must | Draft |
| FR-020 | Keypad rainfall high with its time | Must | Draft |
| FR-021 | Keep the rainfall through a power loss | Should | Draft |
| NFR-001 | Values under 2 s old | Must | Approved |
| NFR-002 | Each tick's work inside the tick | Must | Approved |
| NFR-003 | Derived values within 0.5 °C | Must | Approved |
| NFR-004 | High or low within 3 key presses | Should | Approved |
| NFR-005 | Each input read once a second | Must | Approved |
| NFR-008 | No rain gauge tip lost | Must | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-006 | A device swap touches only its adapter | Must | Approved |
| NFR-007 | Same core on PC and handheld | Should | Approved |
