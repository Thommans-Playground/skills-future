---
name: Override
context: leave
type: value-object
status: approved
definition: "An HR clerk's or system administrator's decision to let through a request the rules refused, with a reason."
aliases: [exception]
relations: []
attributes:
  - { name: by, type: EmployeeId, required: true }
  - { name: role, type: "HR clerk | system administrator", required: true }
  - { name: reason, type: "text, 10 to 500 characters", required: true }
  - { name: at, type: timestamp, required: true }
sources: [FR-018, FR-021, FR-027]
open_questions: []
---

# Override

The brief's safety valve for rules that do not fit a case. It is kept on the request and in the activity log, so a
compliance auditor can see every exception, who made it, when and why (FR-027).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Made once, never changed, meaningless without its request | a change to the rules: the brief wants a logged exception, not a rule change | common practice (a manual exception with a reason) |
| Aggregate root | LeaveRequest | It moves the request out of `RuleRefused` in the same save | | |
