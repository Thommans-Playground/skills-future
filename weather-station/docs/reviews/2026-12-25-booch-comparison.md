# VBench Plan compared with the book's chapter 11

Reference: Booch et al., *Object-Oriented Analysis and Design with Applications*, 3rd ed., chapter 11 (Weather
Monitoring Station). The answer key was written from the chapter by a separate agent and read only after the plan was
approved.

**Caveats.** Graded by the same assistant that wrote the plan: a rough measure. The brief took the chapter's
requirements and hardware assumptions; while reading them the assistant also saw the first lines of the book's
time-and-date class analysis (a 12/24-hour format), and left that out of the plan on purpose.

## Score: 19½ of 39 (50%)

Full = 1, partial = ½, missed = 0.

| # | Checklist item (short) | Score | Where, or what is missing |
|---|---|---|---|
| 1 | Hardware boundary | 1 | context.md, hexagons adapters |
| 2 | 16-point vane, cup counter | 1 | FR-002, FR-003, RULE-002 |
| 3 | One user, keypad and display | 1 | Weather watcher (plus a maintainer, from the who-runs-it question) |
| 4 | Six primary use cases | 1 | UC-001 (basic and derived together), UC-002, UC-003, UC-004, UC-006 |
| 5 | Power failure, sensor failure | 1 | FR-013, FR-014, UC-001 2a, UC-006 |
| 6 | Set units | 1 | UC-005 |
| 7 | High/low key flow (SELECT, flash, UP/DOWN) | ½ | UC-002 at the level of "a measurement key, then high or low" |
| 8 | Set time key flow (fields, wrap-around) | 0 | UC-004 says only "enters the time and date" |
| 9 | Calibrate: pick high/low point, adjust | ½ | one known value; two points left to OPEN-005 |
| 10 | Invalid keys ignored; RUN commits or abandons | ½ | UC-002 1a ignores a wrong key; no commit/abandon key |
| 11 | Power-on steps | ½ | UC-006 checks devices and loads kept data; no key buffer flush |
| 12 | Power-on postconditions (history cleared, trends flat) | 0 | the plan keeps history through power loss instead (FR-014) |
| 13 | Four primary, four derived | 1 | FR-001 to FR-006 |
| 14 | Display shows all eight continuously | 1 | FR-008 |
| 15 | 24-hour high/low with time | 1 | FR-007, DailyExtremes |
| 16 | Two-point linear calibration | ½ | RULE-003 has gain and offset; calibration sets one point |
| 17 | Sampling rates (0.1 s, 0.5 s, 5 min) | ½ | asked (OPEN-002); suggested 1 s for all |
| 18 | Wind speed = turns / interval × boom factor | 1 | FR-003, AC-001-03 |
| 19 | Trend as a slope in [-1, 1] | ½ | rising, steady or falling over 3 hours (OPEN-003) |
| 20 | Humidity %, time and date formats, 12/24 hours | ½ | humidity %; no formats |
| 21 | Display needs only text, lines, circles; labels drawn in software | 0 | layout left to the LCD adapter |
| 22 | Key list | 0 | missed |
| 23 | Each tick's work under 1/60 s | 0 | NFR-002 is freshness, not a tick budget |
| 24 | Thin wrapper per device | 1 | device wrapping mechanism, an adapter per device |
| 25 | Sensor hierarchy | 0 | one Sensor with a kind; no generalisation |
| 26 | Trend kept by the sensor | 0 | DerivedMeasures works trends out: the book rejected that |
| 27 | Wind chill, dew point as objects bound to two sensors | ½ | a domain service |
| 28 | One place owns layout, labels, internationalisation | ½ | LCD adapter owns layout; no internationalisation |
| 29 | Passive sensors, polled | 1 | the sampling mechanism through `weather.Tick` |
| 30 | Input state machine (Running, Selecting, Calibrating, Mode) | 0 | missed |
| 31 | Time and date lifecycle, 12/24 toggle | 0 | missed |
| 32 | Calibration stops sampling of that sensor | 0 | design notes said nothing runs at once: wrong |
| 33 | Time frames chosen over autonomous actors, with the reason | ½ | ticks drive sampling; no alternative weighed |
| 34 | Timer callback, one timer, main loop | ½ | timer adapter drives `Tick` |
| 35 | Sensors collection by kind and id | ½ | one per kind; several asked (OPEN-009, from the roles question) |
| 36 | Per tick: keys first, sample when due, rates changeable | ½ | the core counts ticks to each interval |
| 37 | State machine as an enum and switch | 0 | missed |
| 38 | Release plan by risk: a one-sensor slice first | 0 | plans follow use case order, not risk |
| 39 | Extensibility: rain gauge, serial download | ½ | NFR-001 and its test; no worked example |

## What the new checks did

| Check | Effect here |
|---|---|
| Who runs it | added a maintainer, a start-up device check and resetting a replaced sensor; helped item 5 |
| Roles and delegation | raised several sensors of one kind (OPEN-009): half of item 35 |
| Whole life of each record | asked about clearing the history and resetting settings: both agreed out. It also gave false hints because its verbs lack "choose", "clear" and "reset" |

## What the plan has that the chapter does not

- A failed or out-of-range sensor shown as missing, with its derived figures (RULE-004, RULE-006).
- History, calibration and units kept through a power loss (FR-014).
- Wind chill only where its formula holds (RULE-005).
- Testable criteria with figures for every flow.

## What VBench missed, and why

| Miss | Likely cause in VBench |
|---|---|
| Key-level flows, the input state machine | use cases stop at the goal level; nothing asks for the controller's own modes |
| Calibration stopping sampling | the design notes question on locking was answered for one use case at a time; nothing asks what runs alongside |
| Tick budget, sampling rates | NFRs ask for freshness, not how long each step may take |
| Sensor hierarchy, trend in the sensor | the ontology favours composition and services; no step weighs a generalisation |
| One-sensor slice first | build plans follow `needs`, not risk |

Ideas for VBench: a "modes" question when a device has a keypad or modal UI; a "what runs at the same time" check
across use cases; a time budget prompt for real-time work; ordering the first build plan by risk; and more verbs in
`life.py` (choose, clear, reset).
