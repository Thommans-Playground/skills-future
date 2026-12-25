---
name: Delegation
context: operations
type: value-object
status: draft
definition: "A supervisor's handing of their approvals to one named operator for one shift."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is listed in", to: DutyRoster, from_count: "0..*", to_count: "1" }
attributes:
  - { name: grantedBy, type: "person", required: true }
  - { name: grantedTo, type: "person", required: true }
  - { name: shift, type: "time range", required: true }
sources: [FR-029, FR-032]
open_questions:
  - "OPEN-005: whether a delegated operator may approve everything a supervisor may"
---

# Delegation

A supervisor's handing of their approvals to one named operator for one shift.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by who, to whom and when; it ends with the shift. |  | VBench only |
