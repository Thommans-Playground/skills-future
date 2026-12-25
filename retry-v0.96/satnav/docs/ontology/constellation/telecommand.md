---
name: Telecommand
context: constellation
type: value-object
status: draft
definition: "An authenticated instruction sent to a satellite, with who issued it and why."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: command, type: "text", required: true }
  - { name: authentication, type: "code", required: true }
  - { name: issuedBy, type: "person or system", required: true }
  - { name: reason, type: "text", required: true }
sources: [FR-013, FR-019, FR-032, NFR-016]
open_questions: []
---

# Telecommand

An authenticated instruction sent to a satellite, with who issued it and why.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | An instruction as sent; its record is an AuditRecord. |  | CCSDS telecommand, unverified |
