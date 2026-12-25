---
name: ManagerDecision
context: leave
type: value-object
status: approved
definition: "The approving manager's answer to a request: approve or refuse, who, when, and an optional comment."
aliases: [approval, decision]
relations: []
attributes:
  - { name: outcome, type: "approve | refuse", required: true }
  - { name: by, type: EmployeeId, required: true }
  - { name: at, type: timestamp, required: true }
  - { name: comment, type: "text, up to 500 characters", required: false }
sources: [FR-007, FR-027]
open_questions:
  - "OPEN-001: which manager approves when an employee has several"
---

# ManagerDecision

At most one per request (REQ-003): once made it does not change.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Made once and never changed; it means nothing without its request | an entity with its own approval workflow: the brief allows one approval only | common practice |
| Aggregate root | LeaveRequest | It moves the request's status in the same save | | |
