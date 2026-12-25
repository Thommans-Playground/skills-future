---
name: CompanyEmail
context: leave
type: external-system
status: approved
definition: "The company's e-mail service, reached through the existing middleware, which delivers the application's e-mails."
aliases: [mail server]
relations:
  - { verb: delivers news of, to: LeaveRequestStatusChanged, from_count: "1", to_count: "0..*", kind: dependency }
attributes: []
sources: [FR-013, FR-014, FR-015, CTX-010]
open_questions: []
---

# CompanyEmail

Not ours. The application hands it a message and does not wait for delivery.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Another system we call | | |
| Aggregate root | none | | | |
