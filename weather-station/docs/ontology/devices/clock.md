---
name: Clock
context: devices
type: external-system
status: approved
definition: "The hardware clock giving and keeping the time and date."
relations:
  - { verb: dates, to: Reading, from_count: "1", to_count: "0..*" }
attributes:
  []
sources: [FR-011]
---

# Clock

Reached only through its adapter.
