---
id: RULE-009
name: Rainfall adds up over a rolling day
context: weather
status: draft
statement: "The rainfall is the sum of the non-missing rainfall Readings taken in the 24 hours before now; the rain rate at a minute is the rain of the 60 minutes up to it, in mm/h; the rainfall high is the highest rain rate in the 24 hours before now, and of two equal the later is kept."
applies_to: [RainfallTotal, Extreme, Reading]
satisfies: [FR-017, FR-019, FR-020]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-014: which rainfall is shown"
  - "OPEN-015: what the rainfall high is"
  - "OPEN-017: a key for rain on the given keypad"
---

# RULE-009: Rainfall adds up over a rolling day

Defines what the display and the keypad say about rain. Without it, "rainfall" could mean since midnight, since a reset or
the last hour, and two readers of the same station would disagree.
