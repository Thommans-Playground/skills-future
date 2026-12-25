---
name: KeypadMode
context: weather
type: value-object
status: draft
definition: "What the keypad's keys mean right now: normal, looking up an extreme, calibrating, setting the clock or choosing units."
aliases: [mode]
not_to_be_confused_with:
  - { name: Keypad, because: "Keypad is the device; KeypadMode is what its keys mean at the moment" }
relations: []
attributes:
  - { name: mode, type: "Normal | ShowingExtreme | Calibrating | SettingClock | ChoosingUnits", required: true }
  - { name: since, type: datetime, required: true }
sources: [FR-008, FR-009, FR-010, FR-011, FR-015, FR-020, NFR-004]
open_questions:
  - "OPEN-012: the keypad's actual keys are unknown; the key names here are assumed"
  - "OPEN-017: a key for rain on the given keypad"
  - "OPEN-021: the calibration time-out from the last tip"
---

# KeypadMode

The one controller every keypad use case goes through. Its keys are assumed: `HIGH`, `LOW`, `TEMP`, `PRES`,
`HUM`, `WIND`, `RAIN`, `MODE`, `UP`, `DOWN`, `ENTER`, `CANCEL` (OPEN-012, OPEN-017). With no key pressed for 30 s
(assumed), any mode goes back to `Normal`, abandoning what was not committed; while the rain gauge is being calibrated
the 30 s count from the last tip or key, since pouring the water takes minutes (OPEN-021).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Not saved and not followed over time; the current value replaces the last | entity: nothing needs its history; a power cut returns it to `Normal` | VBench only |
| One controller | one KeypadMode for all keypad use cases | A key means one thing at a time; four use cases share the same keys | a mode per use case: two could claim the same key | the State pattern, common practice |

## Lifecycle

The table is the record. The [state diagram](diagrams/keypad-mode-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Normal` | The WeatherReport is shown; `HIGH`, `LOW` and `MODE` are live | no |
| `ShowingExtreme` | One Extreme is shown over the report | no |
| `Calibrating` | The maintainer is entering a reference value for one Sensor | no |
| `SettingClock` | The maintainer is entering the time and date | no |
| `ChoosingUnits` | The user is choosing metric or imperial | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | power on | timer | | `Normal` | | UC-007 step 5 |
| `Normal` | `HIGH` or `LOW`, then a measurement key | watcher | | `ShowingExtreme` | | UC-003 steps 1-4 |
| `Normal` | `HIGH`, then `RAIN` | watcher | | `ShowingExtreme` | the rainfall high shown | UC-003 4d |
| `ShowingExtreme` | `HIGH` or `LOW`, then a measurement key | watcher | | `ShowingExtreme` | another Extreme shown | UC-003 4c |
| `ShowingExtreme` | `CANCEL`, or 10 s pass | watcher or timer | | `Normal` | | UC-003 step 5 |
| `Normal` | `MODE`, choose calibrate, a measurement key | maintainer | | `Calibrating` | | UC-004 steps 1-3; UC-008 steps 1-3 |
| `Calibrating` | `MODE`, then `ENTER` to clear | maintainer | | `Normal` | calibration cleared; Sensor `Unchecked` | UC-008 step 5 |
| `Calibrating` | `ENTER` | maintainer | RULE-008 | `Normal` | calibration saved | UC-004 step 6 |
| `Normal` | `MODE`, choose clock | maintainer | | `SettingClock` | | UC-005 steps 1-2 |
| `SettingClock` | `ENTER` | maintainer | a real date and time | `Normal` | Clock set | UC-005 step 5 |
| `Normal` | `MODE`, choose units | watcher | | `ChoosingUnits` | | UC-006 steps 1-2 |
| `ChoosingUnits` | `ENTER` | watcher | | `Normal` | Units saved | UC-006 step 4 |
| `Calibrating`, `SettingClock`, `ChoosingUnits` | `CANCEL`, or 30 s with no key (for the rain gauge, no key and no tip) | any | | `Normal` | nothing saved | UC-004 5a, UC-005 3a, UC-006 3a, UC-008 4a |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| any | a key that means nothing in this mode | ignores it; the mode and the screen stay as they were | AC-003-04 |
| `Calibrating` | `ENTER` with a value outside the Sensor's range | refuses: shows "OUT OF RANGE"; stays `Calibrating` | AC-004-02 |
| `SettingClock` | `ENTER` with an impossible date, such as 31 April | refuses: shows "INVALID DATE"; stays `SettingClock` | AC-005-02 |
| `Normal`, after `LOW` | `RAIN`: rainfall has no low | ignores it; "LOW: PICK" stays | AC-003-10 |
| `Calibrating` the rain gauge | `ENTER` with no tip counted | refuses: shows "CAL RAIN NO TIPS"; stays `Calibrating` | AC-004-09 |
