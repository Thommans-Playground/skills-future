---
uid: 01a2abef-b8d3-7b0f-8792-8f03000f87b6
type: review
---

# Retry on v0.94.0 compared with the book's chapter 11

A blind run: a fresh agent ran VBench v0.94.0's Plan from the brief alone, without the book, the answer key or the
first trial. Graded afterwards against the same 39-item key as the first trial (`weather-station/docs/reviews/`).
The grader had read the key; the author of the plan had not. Different authors, so part of the change may be the
author, not VBench. Everything is still draft: nothing here is approved.

## Score: 27½ of 39 (71%), up from 19½ (50%)

| # | Item (short) | First | Retry | Why it moved |
|---|---|---|---|---|
| 7 | High/low key flow | ½ | 1 | key-level steps: HIGH or LOW, PICK prompt, measurement key, value with its time |
| 8 | Set time key flow | 0 | ½ | fields set with UP/DOWN, ENTER to the next, the field flashing; no wrap-around |
| 10 | Wrong keys ignored; commit or abandon | ½ | 1 | ENTER commits, CANCEL or a time-out abandons, other keys ignored |
| 11 | Power-on steps | ½ | 1 | keys pressed during start-up dropped; sensors checked; sampling started |
| 22 | Key list | 0 | 1 | HIGH, LOW, TEMP, PRES, HUM, WIND, MODE, UP, DOWN, ENTER, CANCEL (OPEN-012) |
| 23 | Each tick's work under 1/60 s | 0 | 1 | NFR-002, from the time budget prompt |
| 30 | Input state machine | 0 | 1 | KeypadMode: Normal, ShowingExtreme, Calibrating, SettingClock, ChoosingUnits |
| 32 | Calibration and sampling at once | 0 | ½ | "what else runs": sampling goes on, the calibration is swapped between jobs; the book stops sampling instead |
| 33 | Time frames over autonomous actors | ½ | 1 | a cyclic executive with a fixed job table on the tick, chosen so no locks are needed |
| 34 | Timer callback, one loop | ½ | 1 | the same |
| 37 | State machine as enum and switch | 0 | ½ | KeypadMode as a value object with a lifecycle |
| 38 | Riskiest slice first | 0 | 1 | UC-001's plan: tick, one sensor, the screen, one key, a budget meter |

Unchanged misses: the power-on reset of the history (both runs keep it through power loss), the sensor class
hierarchy, trends kept by the sensor, the 12/24-hour time lifecycle, and the display's drawing primitives.
