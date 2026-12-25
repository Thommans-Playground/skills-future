---
name: Calibration
context: weather
type: value-object
status: draft
definition: "The correction a Sensor applies to its raw value, worked out once from a known reference value: an offset, or for the rain gauge a factor."
aliases: [correction]
not_to_be_confused_with: []
relations: []
attributes:
  - { name: offset, type: "number, SI units; every Sensor but the rain gauge", required: false }
  - { name: factor, type: "number, 0.8 to 1.2; the rain gauge only", required: false }
  - { name: setAt, type: datetime, required: true }
sources: [FR-009, FR-015, FR-016]
open_questions: ["OPEN-010: wind speed from the cup counter may need a per-boom factor", "OPEN-021: the rain gauge factor limits are assumed"]
---

# Calibration

A Sensor reads a little off; the maintainer tells the station the true value once, and from then on every raw value
from that Sensor is corrected by the same offset (RULE-001). It is replaced whole, never edited.

The rain gauge is calibrated differently: the maintainer pours a known amount of water through it, the station counts
the tips, and the factor is the known amount over the tips' nominal amount. Every later tip counts as 0.254 mm times
the factor (RULE-001); tips counted while calibrating are not rain (RULE-010).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined only by its offset and when it was set; a new calibration replaces the old whole | entity: nobody needs a calibration's own history in the brief | WIGOS instrument calibration record (kept with the instrument) |
| Factor for the rain gauge | the true amount over the nominal amount | A tipping bucket's error is a share of the rain (each tip holds a little more or less than 0.01 in), so it grows with the rain; an offset would add rain on a dry day | an offset: wrong at every amount but one | common practice for tipping-bucket gauges: a known volume poured slowly, tips counted |
| Offset only | one offset per Sensor, except the rain gauge | The brief says "calibrate against known values", one point; a gain needs two | offset and gain: a two-point calibration nobody asked for (OPEN-010 may change it for wind) | common practice for single-point calibration |
