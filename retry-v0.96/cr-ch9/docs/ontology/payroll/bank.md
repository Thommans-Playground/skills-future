---
name: Bank
context: payroll
type: external-system
status: draft
definition: "The operator's bank, which pays staff from the payment instruction a released pay run sends and confirms when it has paid."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: []
sources: [FR-051, CTX-017]
open_questions:
  - "OPEN-023: which bank, payment format and cut-off"
---

# Bank

The operator's bank, which pays staff from the payment instruction a released pay run sends and confirms when it has paid. Reached through an anti-corruption layer, the `bank-link` adapter.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | The bank's system is not ours; its format is kept out of the core. |  | ISO 20022 pain.001 and pain.002 (unverified) |
