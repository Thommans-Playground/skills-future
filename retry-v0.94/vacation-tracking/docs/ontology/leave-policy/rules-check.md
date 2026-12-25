---
name: RulesCheck
context: leave-policy
type: domain-service
status: approved
definition: "Judges one LeaveRequest against the rules in force for the employee's site and the leave type on the day it is submitted, and returns every RuleBreach found."
aliases: [rule engine, policy check]
relations:
  - { verb: reads, to: LeavePolicy, from_count: "1", to_count: "1..2", kind: dependency }
  - { verb: returns, to: RuleBreach, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-002, FR-003, FR-008, NFR-002]
open_questions: []
---

# RulesCheck

Takes the request, the employee's balance and their other requests, and the company and site policies; gives back the
breaches, empty when the request passes. It returns every breach, not the first, so the employee can fix everything
at once (FR-003).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | The decision needs a request, a balance and two policies; it belongs to none of them | a method on LeaveRequest: the request would have to know every policy | DMN decision service, unverified |
| Aggregate root | none: it changes nothing | | | |
