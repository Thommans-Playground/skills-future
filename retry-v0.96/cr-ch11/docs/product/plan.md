---
uid: 01a2abc7-8bc4-7742-b367-645bd4a535e6
type: product
updated: 2026-12-25
status: approved
---

# Plan

Planned from the requests (REQ-001 to REQ-005), before requirements exist. A draft built on guesses where marked.

## Story map

| | Set the station up | Watch the weather | Look up an extreme | Keep it right |
|---|---|---|---|---|
| First slice | Set the time and date (REQ-004) | Measure temperature and show it with the time (REQ-001, REQ-002) | Ask for the temperature high or low and see when (REQ-003) | Calibrate the temperature sensor (REQ-004) |
| Next | Choose units (new) | Measure wind, pressure, humidity; derive wind chill, dew point, trends; show all eight (REQ-001, REQ-002) | High or low of every primary (REQ-003) | Calibrate every sensor (REQ-004); show a failed sensor as missing (new) |
| Later | Check the sensors at start-up (new) | Keep the extremes through a power loss (new) | | Replace a sensor or the display without touching the rest (REQ-005) |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Clock | cannot start: no 24-hour window, no time on screen | first slice |
| Measuring and display | cannot start: sees nothing | first slice |
| Keypad lookup | gets stuck at "how cold did it get?" | first slice, thin (one measurement) |
| Calibration | notices nothing at first, loses trust later | first slice, thin (one sensor) |
| Derived values | notices only later: does the sums | next |

## What comes before what

The order is drawn from each use case's `needs:` in the
[dependency graph](../usecases/diagrams/dependency-graph.puml): UC-001 first, then UC-002, UC-003, UC-004 and UC-007,
then UC-005, UC-006 and UC-008.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Measure the four primaries and wind direction | REQ-001 | Must | The brief's core |
| Derive wind chill, dew point and the two trends | REQ-001 | Must | In the brief, and the quick win in discovery |
| Show all eight and the time, always | REQ-002 | Must | In the brief |
| Keep the 24-hour high and low | REQ-002 | Must | In the brief |
| Keypad high or low with its time | REQ-003 | Must | In the brief |
| Calibrate sensors; set time and date | REQ-004 | Must | In the brief |
| Sensors and devices swappable | REQ-005 | Must | In the brief; shapes the whole design |
| Show a failed sensor as missing | new | Should | A wrong value shown as right breaks trust (discovery issue) |
| Keep the extremes through a power loss | new | Should | Without it, a power cut loses the night's low |
| Choose units | new | Should | The brief names none (OPEN-006) |
| Start-up check of the sensors | new | Could | Finds a dead sensor before it shows a wrong value |
| History beyond 24 hours | new | Won't | Not in the brief; a later possibility |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| Sampling every sensor and redrawing the display fits in the time between 1/60 s ticks on the target machine | proof of concept: a loop on the target with stub sensors, timed | If not, sample sensors at different rates and redraw only what changed |
| Wind speed can be worked out from the cup counter well enough | proof of concept with the real boom | If not, a different wind sensor and adapter |
| People read the derived values | prototype shown to two or three likely users | If not, derived values move to Could |

## Hypotheses

> We believe showing every value, derived ones included, on one screen for a weather watcher will lead to answering
> their question in one glance. We will know we are right when most glances need no key press, by the end of a trial.
> We will check it by a short trial with a key-press log.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| 1 | The tick budget holds all sampling and drawing | high: the whole design rests on one loop | every tick finishes in time, on the target, threshold unknown until the target is named (OPEN-005) | proof of concept | baseline only |
| 2 | Glances answer the question | medium: the brief asks for it, but no user did | unknown: set before the trial | trial with a key-press log | baseline only |

## Suggested changes

For `/vbench:requirements` to take in as requests:

- Choose units (new): the brief names none (OPEN-006).
- Show a failed sensor as missing (new): from OPEN-004.
- Keep the extremes and settings through a power loss (new): from OPEN-004.
- Check the sensors at start-up (new).
