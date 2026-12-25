---
name: LeaveType
context: leave
type: value-object
status: approved
definition: "The kind of leave asked for: vacation, sick leave or personal time."
aliases: [absence type]
relations: []
attributes:
  - { name: code, type: "vacation | sick | personal", required: true }
sources: [FR-001, FR-010]
open_questions:
  - "OPEN-005: is sick leave asked for ahead, recorded after, or both"
---

# LeaveType

The three kinds the brief names. Each LeavePolicy says, per leave type, how much is given a year and which rules
apply, so a new kind is a policy change and a code change only where its rules are new.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A fixed list of codes with no life of its own | an aggregate kept by HR: nobody asked to add leave types, and each needs its own rules anyway | SAP HCM absence types, unverified |
| Aggregate root | none: used by LeaveRequest, LeaveBalance and LeaveRule | it is a code | | |
