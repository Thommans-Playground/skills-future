---
name: TracksideEquipment
context: railway
type: external-system
status: approved
definition: "Equipment along the track (switches, signals, location sensors) that receives routes and reports readings and failures."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "reports on", to: TrackSection, from_count: "0..*", to_count: "1..*" }
attributes: []
sources: [FR-005, FR-006, FR-007]
open_questions:
  - "OPEN-006: which trackside equipment exists"
---

# TracksideEquipment

Equipment along the track (switches, signals, location sensors) that receives routes and reports readings and failures.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Existing equipment we must reuse (CTX-011); we do not build it. | — | RailTopoModel (UIC IRS 30100), railML 3 infrastructure |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).
