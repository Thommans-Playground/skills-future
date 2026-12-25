---
name: RuleBreach
context: leave-policy
type: value-object
status: approved
definition: "One rule a request breaks: which rule, and the plain words that tell the employee why."
aliases: [refusal reason]
relations:
  - { verb: names, to: LeaveRule, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: rule, type: "RuleId, or RULE- ID for a model rule", required: true }
  - { name: message, type: text, required: true }
sources: [FR-003]
open_questions: []
---

# RuleBreach

"You have 6 vacation days left; this request needs 10." The leave context keeps a copy on the refused request.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | No identity; copied onto the request as it was when judged | a link to the live rule only: a later rule change would rewrite why it was refused | common practice |
| Aggregate root | none in this context; copied into LeaveRequest | | | |
