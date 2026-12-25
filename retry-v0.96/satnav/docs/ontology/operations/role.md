---
name: Role
context: operations
type: value-object
status: draft
definition: "What a person may do in the system: operator, supervisor or maintainer."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: name, type: "operator | supervisor | maintainer", required: true }
sources: [FR-028, FR-029, FR-044]
open_questions: []
---

# Role

What a person may do in the system: operator, supervisor or maintainer.

One person may hold the operator and maintainer roles together; a supervisor is also an operator.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A role is defined by its name; people hold roles. |  | role-based access control, general knowledge |
