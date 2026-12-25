# Grade: CR-001 add rainfall (ch11, Weather Monitoring Station)

| # | Item (short) | Score | Evidence |
|---|---|---|---|
| 1 | Rainfall as new primary measurement | ½ | FR-016 (measure rainfall), REQ-011 added; but rainfall is explicitly kept *out* of the four primaries (MeasurementKind "Rainfall not a primary", CTX-008/FR-001/FR-006 left unchanged). A reasoned deviation from the book's "fifth primary". |
| 2 | Display / 24h high-low / calibration / units include rainfall (in/mm) | 1 | FR-007 dropped for FR-018 "all nine measurements"; FR-019/FR-020 24-hour rain-rate high; calibration covered by FR-009 with RULE-001/RULE-008 changed; units via FR-011, AC-006-01 adds mm/in (OPEN-016). |
| 3 | Rainfall sensor as historical + calibrating sensor | 1 | Project has a flat Sensor aggregate: sensor.md gains the rain gauge as a sixth Sensor with its own Calibration (factor), history kept in new RainfallTotal; not a Trend. Fair mapping. |
| 4 | Sensor-name list + Sensors collection sampled | 1 | MeasurementKind "ten kinds" incl. rainfall; six Sensors / six SensorPort adapters; AC-001-01 counts the rain gauge's read. |
| 5 | Sampling rate in schedule | 1 | hexagons.md tick schedule: "each sensor once a second, the rain gauge's tip count included"; NFR-008 count read at least once a second. |
| 6 | Display manager: item, position, label | ½ | WeatherReport gains ninth value, UC-002 shows rainfall, `---` when failed, 0.1 mm/0.01 in precision. No LCD layout position or static label addressed. |
| 7 | InputManager state machine + keypad RAIN key | 1 | KeypadMode gains `RAIN` key, keypad-mode-states.puml updated, calibration time-out counts from last tip or key; AC-003-10 (LOW then RAIN ignored); OPEN-017 asks whether the given keypad has a rain key. |
| 8 | Use cases: Max/Min, Calibrate, Units, Power On | 1 | UC-003 rainfall high, UC-004 poured-water calibration, UC-006 converts rainfall, UC-007 loads/checks it at start-up (AC-007-06/07). |
| 9 | Time-frame architecture and timer unchanged | 1 | Tick schedule mechanism kept as-is; only the rain read added as a job. Timer/tick adapter untouched. Not stated explicitly as "unchanged". |
| 10 | Existing sensors, derived values, LCD/keypad devices unchanged | 1 | CR record: FR-001, FR-006, FR-008, NFR-005 hold word for word; RULE-002/003/007 unchanged; WeatherCalculator, DisplayPort contract and SensorPort contract unchanged; calibration change scoped to the rain gauge only. |
| 11 | 24h high/low fits poorly with accumulation | 1 | OPEN-015: high = highest rain rate in 60 min, "no low, since a low of rainfall is always nothing"; MeasurementKind rationale. |
| 12 | Customer question on displayed total / meaning of highest | 1 | OPEN-014 (rolling 24h vs since midnight vs reset), OPEN-015 (meaning of high); also in requirements "Asked" table. |
| 13 | LCD space and keypad key as hardware risks | ½ | Keypad key flagged (OPEN-017, keypad is given hardware CTX-009). LCD space for a ninth item never raised. |
| 14 | Build increment (sensor, display, UI) + regression tests | ½ | Change folded into all eight existing plans (new step S-09 RainfallTotal, extended steps/criteria), build order kept; existing criteria still listed in checks, but no distinct increment and no explicit regression-testing statement for existing sensors. |
| 15 | Missed tips / sampling budget / calibration meaning | 1 | NFR-008 "none lost, none counted twice, up to 2 tips/s"; open architecture choice on counting tips (hardware counter or edge interrupt, debounce); calibration redefined as a factor because a tipping bucket's error grows with rain; RULE-010 poured water is not rain. |

**Total: 13 / 15**

- Strong analysis: the accumulating-quantity problem is spotted and resolved deliberately (rolling 24-hour total, rate high, no low), with the customer questions logged as OPEN-014 to OPEN-021.
- It also caught the technical risks: tips lost between reads (NFR-008, open counting choice), calibration as a factor rather than an offset, and poured water counted as rain. Existing sensors, derived values and the tick mechanism were left alone, with reasons given.
- Missed: LCD space and layout for a ninth item, and an explicit build increment with regression testing. It deviated from the book by not making rainfall a fifth primary, though it argued the case.
- Over-reached: every use case (including UC-005 set time/date and UC-008) and all eight plans went back to draft/proposed (sized XXL). It also added scope nobody asked for: FR-021 power-loss persistence, snow (OPEN-019) and an NFR-006 rewording question (OPEN-020). The "decision" was assumed, not asked.
