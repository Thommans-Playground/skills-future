---
name: Calibration
context: weather
type: value-object
status: approved
definition: "The correction a Sensor applies to its raw value, worked out once from a known reference value."
aliases: [correction]
not_to_be_confused_with: []
relations: []
attributes:
  - { name: offset, type: "number, SI units", required: true }
  - { name: setAt, type: datetime, required: true }
sources: [FR-009, FR-015]
open_questions: ["OPEN-010: wind speed from the cup counter may need a per-boom factor"]
---

# Calibration

A Sensor reads a little off; the maintainer tells the station the true value once, and from then on every raw value
from that Sensor is corrected by the same offset (RULE-001). It is replaced whole, never edited.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined only by its offset and when it was set; a new calibration replaces the old whole | entity: nobody needs a calibration's own history in the brief | WIGOS instrument calibration record (kept with the instrument) |
| Offset only | one offset per Sensor | The brief says "calibrate against known values", one point; a gain needs two | offset and gain: a two-point calibration nobody asked for (OPEN-010 may change it for wind) | common practice for single-point calibration |
